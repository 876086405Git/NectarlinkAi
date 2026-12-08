// SPDX-License-Identifier: GPL-3.0-or-later
package app.nectarlink.services.client

import app.nectarlink.services.ServiceStatus
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WeavelaServiceClientTest {
    @Test
    fun pinnedServiceCertificatesAreValidSha256Digests() {
        assertTrue(WeavelaServiceContract.TRUSTED_SERVICE_CERT_SHA256.isNotEmpty())
        for (digestHex in WeavelaServiceContract.TRUSTED_SERVICE_CERT_SHA256) {
            val bytes = WeavelaServiceClient.decodeSha256Hex(digestHex)
            assertNotNull("Expected valid 32-byte SHA-256 hex digest for $digestHex", bytes)
            assertEquals(32, bytes!!.size)
        }
    }

    @Test
    fun decodeSha256HexNormalizesCaseAndColonsAndRejectsInvalid() {
        val raw = "E055B7E6A622168DA36E7B9F730369C8F140E5BA87DF1E16F31FD754434EEA0D"
        val colons = "e0:55:b7:e6:a6:22:16:8d:a3:6e:7b:9f:73:03:69:c8:f1:40:e5:ba:87:df:1e:16:f3:1f:d7:54:43:4e:ea:0d"
        val decodedRaw = WeavelaServiceClient.decodeSha256Hex(raw)
        val decodedColons = WeavelaServiceClient.decodeSha256Hex(colons)
        assertNotNull(decodedRaw)
        assertArrayEquals(decodedRaw, decodedColons)
        assertNull(WeavelaServiceClient.decodeSha256Hex(""))
        assertNull(WeavelaServiceClient.decodeSha256Hex("abcd"))
        assertNull(WeavelaServiceClient.decodeSha256Hex("g".repeat(64)))
    }

    @Test
    fun matchesAnyDigestRequiresExactMatch() {
        val allowed = WeavelaServiceContract.TRUSTED_SERVICE_CERT_SHA256.mapNotNull(WeavelaServiceClient::decodeSha256Hex)
        val matching = WeavelaServiceClient.decodeSha256Hex("e055b7e6a622168da36e7b9f730369c8f140e5ba87df1e16f31fd754434eea0d")!!
        val bogus = ByteArray(32) { 0x42 }
        assertTrue(WeavelaServiceClient.matchesAnyDigest(matching, allowed))
        assertFalse(WeavelaServiceClient.matchesAnyDigest(bogus, allowed))
        assertFalse(WeavelaServiceClient.matchesAnyDigest(matching, emptyList()))
    }

    @Test
    fun uninstallPackageLimitsRejectWeavelaAndMalformedPackages() {
        assertEquals("sn.nectarlink.services", WeavelaServiceContract.SERVICE_PACKAGE)
        assertEquals("sn.nectarlink.services.ACTION_BIND", WeavelaServiceContract.ACTION_BIND)
        assertEquals("sn.nectarlink.services.ACTION_SETTINGS", WeavelaServiceContract.ACTION_SETTINGS)
        assertTrue(WeavelaServiceContract.isAllowedUninstallPackage("com.example.app", "app.nectarlink"))
        assertTrue(WeavelaServiceContract.isAllowedUninstallPackage("org.Some_App.v2", "app.nectarlink"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("app.nectarlink", "app.nectarlink"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("app.nectarlink.dev", "app.nectarlink"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("app.nectarlink.services", "app.nectarlink"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("sn.nectarlink.services", "app.nectarlink"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("sn.nectarlink.services.dev", "app.nectarlink"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("com.custom.fork", "com.custom.fork"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("com.example.app; reboot"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("--user 0 com.example.app"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage("com"))
        assertFalse(WeavelaServiceContract.isAllowedUninstallPackage(""))
    }

    @Test
    fun backgroundLaunchAndProvisioningRestrictPackageAndActivity() {
        val allowed = setOf("app.nectarlink", "app.nectarlink.dev")
        val pcStart = WeavelaServiceContract.ALLOWED_BACKGROUND_ACTIVITY
        assertTrue(WeavelaServiceContract.isAllowedBackgroundLaunch("app.nectarlink", pcStart, allowed))
        assertTrue(WeavelaServiceContract.isAllowedBackgroundLaunch("app.nectarlink.dev", pcStart, allowed))
        assertFalse(WeavelaServiceContract.isAllowedBackgroundLaunch("app.nectarlink", "app.nectarlink.android.MainActivity", allowed))
        assertFalse(WeavelaServiceContract.isAllowedBackgroundLaunch("com.other.app", pcStart, allowed))
        assertFalse(WeavelaServiceContract.isAllowedBackgroundLaunch("app.nectarlink", "", allowed))

        assertTrue(WeavelaServiceContract.isAllowedProvisionPackage("app.nectarlink", allowed))
        assertFalse(WeavelaServiceContract.isAllowedProvisionPackage("com.other.app", allowed))
        assertFalse(WeavelaServiceContract.isAllowedProvisionPackage("invalid", allowed))
    }

    @Test
    fun displayPointerBrightnessAndShellCommandsEnforceHelperLimits() {
        assertTrue(WeavelaServiceContract.isAllowedBrightness(0))
        assertTrue(WeavelaServiceContract.isAllowedBrightness(255))
        assertFalse(WeavelaServiceContract.isAllowedBrightness(-1))
        assertFalse(WeavelaServiceContract.isAllowedBrightness(256))

        assertTrue(WeavelaServiceContract.isAllowedDisplayRequest(1080, 1920, 320, 8_000_000, 60, "h264"))
        assertFalse(WeavelaServiceContract.isAllowedDisplayRequest(8, 1920, 320, 8_000_000, 60, "h264"))
        assertFalse(WeavelaServiceContract.isAllowedDisplayRequest(1080, 1920, 50, 8_000_000, 60, "h264"))
        assertFalse(WeavelaServiceContract.isAllowedDisplayRequest(1080, 1920, 320, 0, 60, "h264"))
        assertFalse(WeavelaServiceContract.isAllowedDisplayRequest(1080, 1920, 320, 8_000_000, 60, "vp9"))

        assertTrue(WeavelaServiceContract.isAllowedPointerStart("left", 0.5f))
        assertTrue(WeavelaServiceContract.isAllowedPointerStart("right", 0.0f))
        assertFalse(WeavelaServiceContract.isAllowedPointerStart("top", 0.5f))
        assertFalse(WeavelaServiceContract.isAllowedPointerStart("left", Float.NaN))

        val allowed = setOf("app.nectarlink", "app.nectarlink.dev")
        assertTrue(WeavelaServiceContract.isAllowedShellCommand("svc wifi enable", allowed))
        assertTrue(WeavelaServiceContract.isAllowedShellCommand("settings put system screen_brightness 128", allowed))
        assertTrue(WeavelaServiceContract.isAllowedShellCommand("pm uninstall com.example.app", allowed))
        assertTrue(
            WeavelaServiceContract.isAllowedShellCommand(
                "am start -n app.nectarlink/${WeavelaServiceContract.ALLOWED_BACKGROUND_ACTIVITY}",
                allowed,
            ),
        )
        assertFalse(WeavelaServiceContract.isAllowedShellCommand("pm uninstall app.nectarlink", allowed))
        assertFalse(WeavelaServiceContract.isAllowedShellCommand("pm uninstall app.nectarlink.dev", allowed))
        assertFalse(WeavelaServiceContract.isAllowedShellCommand("am start -n app.nectarlink/.MainActivity", allowed))
        assertFalse(WeavelaServiceContract.isAllowedShellCommand("am start -n com.example/.MainActivity", allowed))
        assertFalse(WeavelaServiceContract.isAllowedShellCommand("reboot", allowed))
    }

    @Test
    fun apiVersionHandshakeRejectsUnknownAndMismatchedVersions() {
        assertTrue(WeavelaServiceContract.isSupportedApiVersion(WeavelaServiceContract.API_VERSION))
        assertFalse(WeavelaServiceContract.isSupportedApiVersion(0))
        assertFalse(WeavelaServiceContract.isSupportedApiVersion(-1))
        assertFalse(WeavelaServiceContract.isSupportedApiVersion(WeavelaServiceContract.API_VERSION + 1))

        fun status(version: Int, enabled: Boolean = true, authorized: Boolean = true) = ServiceStatus(
            apiVersion = version,
            serviceEnabled = enabled,
            callerAuthorized = authorized,
            privilegedApp = true,
            capabilities = 0L,
            callAudioSupported = false,
            uhidAvailable = true,
            virtualDeviceSupported = true,
        )

        assertNull(
            WeavelaServiceClient.handshakeRejectionReason(
                WeavelaServiceContract.API_VERSION,
                status(WeavelaServiceContract.API_VERSION),
            ),
        )
        assertNotNull(WeavelaServiceClient.handshakeRejectionReason(0, status(1)))
        assertNotNull(WeavelaServiceClient.handshakeRejectionReason(2, status(2)))
        assertNotNull(WeavelaServiceClient.handshakeRejectionReason(1, status(2)))
        assertNotNull(WeavelaServiceClient.handshakeRejectionReason(1, null))
        assertEquals(
            "service disabled",
            WeavelaServiceClient.handshakeRejectionReason(1, status(1, enabled = false)),
        )
        assertEquals(
            "caller not authorized",
            WeavelaServiceClient.handshakeRejectionReason(1, status(1, authorized = false)),
        )
    }
}
