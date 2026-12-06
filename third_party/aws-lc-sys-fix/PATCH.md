# aws-lc-sys 0.47.0 — local patch

This directory is a copy of `aws-lc-sys` 0.47.0 with the minimum changes needed to
build it with MSVC on Windows. `Cargo.toml` at the repository root points
`[patch.crates-io]` here.

## Why

Upstream cannot build with MSVC at all. Two independent defects:

### 1. Compiler feature probes fail under /WX

`builder/cc_builder.rs::compiler_check` compiles a probe with
`warnings_into_errors(true)` and suppresses unused-parameter warnings only for
GNU/Clang:

```rust
if compiler.is_like_gnu() || compiler.is_like_clang() {
    cc_build.flag("-Wno-unused-parameter");
}
```

On MSVC that leaves `C4100` (unreferenced formal parameter) unsuppressed, so
every probe fails and the build aborts. Worse, MSVC defaults `.c` files to C89,
where the probes' `alignas`/`alignof` are unknown identifiers, so they fail
before C4100 even matters.

**Fix:** add an MSVC branch that passes `/std:c11` and `-wd4100`.

### 2. A define whose value contains a space

`builder/cc_builder.rs` defines:

```rust
BuildOption::define("_STL_EXTRA_DISABLED_WARNINGS", "4774 4987")
```

`cc` renders a define as `-DKEY=VALUE` without quoting, so the space splits it
into two arguments. `cl` then reads `4987` as a stray source file (warning
D9024/D9027) and, combined with the large number of `-I`/`-D` flags, fails the
compile with `error D8050: could not put the command line into the debug
record`.

**Fix:** use `4774;4987`. The STL's own `_STL_EXTRA_DISABLED_WARNINGS` macro
accepts semicolons, so nothing is lost.

## Also required on Windows

- **nasm** on `PATH` (aws-lc assembles x86_64 code).
- **cmake** on `PATH`.
- A **short, ASCII build path with no 8.3 short name**. MSVC fails with D8050
  when the output path contains a `~` (for example `C:\...\NECTAR~2\...`).
  Build from something like `C:\nlsrc`, not from a long directory on a volume
  that generates 8.3 names.

## Removal

Delete this directory and the `aws-lc-sys` line from `[patch.crates-io]` in the
root `Cargo.toml` once upstream fixes both defects.