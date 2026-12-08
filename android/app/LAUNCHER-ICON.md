# Why the launcher icon is PNG, not an adaptive icon

`res/mipmap-anydpi-v26/ic_launcher.xml` was removed. The launcher icon is now
plain PNGs, `res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`, taken
from `assets/brand/icon-*.png`.

## What went wrong

A release APK drew the Android robot instead of the app mark, and PackageManager
logged:

```
Failure retrieving resources for app.nectarlink.dev:
  Drawable app.nectarlink.dev:mipmap/ic_launcher with resource ID #0x7f0b0000
```

The debug APK, built from the same sources, showed the icon. Comparing the two:

| | `drawable/ic_launcher_foreground.xml` |
| :--- | :--- |
| debug | 1808 bytes, one file |
| release | 2312 bytes **plus `$ic_launcher_foreground__0` to `__5`**, 664 bytes each |

A release build splits a vector drawable into those `$name__N` pieces. The
adaptive icon names `@drawable/ic_launcher_foreground`, which no longer matches,
so the icon cannot be drawn.

## What did not fix it

- `res/raw/keep.xml` with `tools:keep` for the icon resources
- `isShrinkResources = false`
- `android.enableResourceOptimizations = false` — **deprecated in AGP 9**; the build
  logs `WARNING: The option setting ... is deprecated` and ignores it
- `isMinifyEnabled = false` — the pieces are still split, so R8 is not the cause

## Restoring an adaptive icon

If a later AGP stops splitting the vector, this file works again as
`res/mipmap-anydpi-v26/ic_launcher.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
```

Keep the PNGs as well: they are the fallback for anything below API 26 and the
only icon that is proven to work today.
