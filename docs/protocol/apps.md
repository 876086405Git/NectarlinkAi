# Apps service (protocol v0)

A PC tells a paired device which apps it has installed, and starts one when
asked. The far PC decides whether any of this is answered: its own
"Share PC apps" switch is the gate, the same way "Share PC storage" gates
the storage service.

This is how a phone shows a PC's apps as a grid of cards, and how tapping
one runs it on the PC rather than on the phone.

## 1. Capabilities

| Capability | Offered by | Meaning |
| --- | --- | --- |
| `apps.list` | PCs | Lists the apps installed on this PC, with icons. |
| `apps.open` | PCs | Starts one of those apps on this PC. |

A device offers neither while its "Share PC apps" switch is off. The switch
is per device, so one phone may see a PC's apps while another does not.

## 2. Control-stream messages

All four are ordinary control-stream envelopes (`v0.md` §4).

### 2.1 `apps.list`

Request body: `{}`.

Answered with `apps.entries`, whose body is `{ "entries": [AppEntry...] }`.

An `AppEntry` is:

| Field | Type | Meaning |
| --- | --- | --- |
| `name` | string | What a person reads, e.g. `"Microsoft Edge"`. 1-255 UTF-8 bytes. |
| `target` | string | What `apps.open` names the app by. 1-1024 UTF-8 bytes. |
| `args` | string? | Arguments its shortcut carries, so opening it behaves as the shortcut would. |
| `icon` | string? | A PNG, base64, of the app's icon. At most 64 KiB of base64. |

A device that sends no icons leaves `icon` out, and a viewer draws its own
mark instead. Nothing else changes for it.

At most 200 entries fit one answer. A PC with more sends the ones a person
is most likely to want and leaves the rest out; a viewer must not assume it
has seen every app.

### 2.2 `apps.open`

Request body:

```json
{ "target": "C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe",
  "args": "--profile-directory=\"Profile 2\"" }
```

`target` must be one this PC listed. A target it did not list is refused with
`denied`, so a paired device cannot run an arbitrary program by naming it.

Answered with `apps.opened`, whose body is `{ "opened": true }` or
`{ "opened": false }`. `true` means the PC asked the system to start it; it
does not promise the app came up.

## 3. Security and privacy

- The list is the apps a person can already start from the Start menu. It
  reveals what is installed, which is why the switch is off by default and
  is per device.
- `apps.open` starts only a target the same PC listed in this session. The
  list is the allow-list.
- A viewer must not log app names (protocol v0 §11).
- Icons are pictures of programs, not of the person's files.
