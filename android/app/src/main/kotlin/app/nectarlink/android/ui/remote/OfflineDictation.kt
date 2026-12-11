// SPDX-License-Identifier: GPL-3.0-or-later
package app.nectarlink.android.ui.remote

import android.content.Context
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import org.json.JSONObject
import org.vosk.Model
import org.vosk.Recognizer
import java.io.File
import java.util.concurrent.atomic.AtomicBoolean
import java.util.zip.ZipInputStream

/**
 * Offline speech recognition for the Dictate key, used when the phone has no
 * system `SpeechRecognizer` at all (many Chinese ROMs ship none, so
 * `isRecognitionAvailable` is false and the app used to show
 * "this phone doesn't have speech recognition installed").
 *
 * The model ships in the APK as `assets/vosk/model-cn.zip` and is unpacked
 * once into the app's files directory; after that everything runs on the
 * device and offline.
 */
class OfflineDictation(context: Context) {

    private val app: Context = context.applicationContext

    @Volatile private var model: Model? = null
    @Volatile private var preparing = false
    @Volatile private var failed = false

    private var worker: Thread? = null
    private val running = AtomicBoolean(false)

    /** Loads (and on first use unpacks) the model. Safe to call repeatedly. */
    fun prepare(onReady: () -> Unit, onFailed: () -> Unit) {
        synchronized(this) {
            model?.let { onReady(); return }
            if (preparing) return
            preparing = true
        }
        Thread({
            val loaded = synchronized(this) {
                runCatching { loadModel() }
                    .onFailure { failed = true }
                    .getOrNull()
            }
            synchronized(this) { preparing = false }
            if (loaded != null) {
                model = loaded
                onReady()
            } else {
                onFailed()
            }
        }, "weavela-vosk-prepare").apply { isDaemon = true }.start()
    }

    private fun loadModel(): Model {
        val root = File(app.filesDir, "vosk")
        val dir = File(root, "model-cn")
        val marker = File(root, VERSION_FILE)
        if (!marker.isFile || marker.readText().trim() != MODEL_VERSION) {
            dir.deleteRecursively()
            dir.mkdirs()
            unpack(dir)
            marker.writeText(MODEL_VERSION)
        }
        return Model(dir.absolutePath)
    }

    /**
     * Streams the model zip out of the APK; about 42 MB of small files. The zip
     * wraps everything in one top-level folder (`vosk-model-small-cn-0.22/`),
     * which Vosk doesn't expect, so that prefix is stripped: the model has to
     * end up with `am/final.mdl` directly inside [target].
     */
    private fun unpack(target: File) {
        app.assets.open("vosk/model-cn.zip").use { raw ->
            ZipInputStream(raw.buffered(1 shl 16)).use { zip ->
                var prefix: String? = null
                while (true) {
                    val entry = zip.nextEntry ?: break
                    if (prefix == null) {
                        prefix = if (entry.name.contains('/')) {
                            entry.name.substringBefore('/') + "/"
                        } else {
                            ""
                        }
                    }
                    val name = entry.name.removePrefix(prefix.orEmpty())
                    if (name.isEmpty()) continue
                    val out = File(target, name)
                    if (entry.isDirectory) {
                        out.mkdirs()
                        continue
                    }
                    out.parentFile?.mkdirs()
                    out.outputStream().buffered().use { zip.copyTo(it, 1 shl 16) }
                    zip.closeEntry()
                }
            }
        }
        check(File(target, "am/final.mdl").isFile) { "the speech model didn't unpack" }
    }

    /**
     * Records until [stop]; partial text arrives as it is recognized, the last
     * full sentence through [onFinal] (blank when nothing was heard).
     */
    fun start(onPartial: (String) -> Unit, onFinal: (String) -> Unit, onFailed: () -> Unit) {
        val ready = synchronized(this) { model } ?: run { onFailed(); return }
        if (!running.compareAndSet(false, true)) return
        val thread = Thread({
            val sampleRate = SAMPLE_RATE
            var recorder: AudioRecord? = null
            var recognizer: Recognizer? = null
            try {
                recognizer = Recognizer(ready, sampleRate.toFloat())
                val min = AudioRecord.getMinBufferSize(
                    sampleRate,
                    AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT,
                )
                val bufSamples = maxOf(min / 2, SAMPLE_COUNT)
                recorder = AudioRecord(
                    MediaRecorder.AudioSource.VOICE_RECOGNITION,
                    sampleRate,
                    AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT,
                    bufSamples * 2,
                )
                if (recorder.state != AudioRecord.STATE_INITIALIZED) {
                    onFailed()
                    return@Thread
                }
                recorder.startRecording()
                val pcm = ShortArray(bufSamples)
                var lastShown = ""
                while (running.get()) {
                    val read = recorder.read(pcm, 0, pcm.size)
                    if (read <= 0) continue
                    recognizer.acceptWaveForm(pcm, read)
                    val partial = textOf(recognizer.partialResult, "partial")
                    if (partial.isNotEmpty() && partial != lastShown) {
                        lastShown = partial
                        onPartial(partial)
                    }
                }
                onFinal(textOf(recognizer.finalResult, "text"))
            } catch (_: Throwable) {
                onFailed()
            } finally {
                running.set(false)
                runCatching { recorder?.stop() }
                runCatching { recorder?.release() }
                runCatching { recognizer?.close() }
            }
        }, "weavela-vosk-recognize").apply { isDaemon = true }
        worker = thread
        thread.start()
    }

    /** Ends the recording; the worker delivers the final text. */
    fun stop() {
        running.set(false)
    }

    /** Ends the recording and drops any pending result. */
    fun cancel() {
        running.set(false)
        worker?.interrupt()
        worker = null
    }

    fun close() {
        cancel()
        synchronized(this) {
            runCatching { model?.close() }
            model = null
        }
    }

    private fun textOf(json: String?, key: String): String =
        runCatching { JSONObject(json.orEmpty()).optString(key, "").trim() }.getOrDefault("")

    private companion object {
        const val SAMPLE_RATE = 16000
        const val SAMPLE_COUNT = 3200
        const val MODEL_VERSION = "vosk-model-small-cn-0.22-1"
        const val VERSION_FILE = "model.version"
    }
}
