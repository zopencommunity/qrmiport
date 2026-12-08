[![Automatic version updates](https://github.com/zopencommunity/qrmiport/actions/workflows/bump.yml/badge.svg)](https://github.com/zopencommunity/qrmiport/actions/workflows/bump.yml)

# qrmi

Port of [QRMI](https://github.com/qiskit-community/qrmi) (Quantum Resource
Management Interface) for z/OS — a thin, vendor-agnostic layer to access,
control and monitor underlying on-prem or cloud quantum computers.

This is a **pure-Rust port built via cross-compilation**: the Rust code is
compiled on a LoP (Linux on Power) machine with IBM's cross `rustc` targeting
`s390x-ibm-zos` (GOFF object output), and the final link happens on z/OS.

## What gets installed

| Artifact | Description |
|---|---|
| `lib/libqrmi.a` | Static library containing all cross-compiled GOFF objects (qrmi crate + dependencies + Rust standard library) |
| `bin/qrmi_smoke_test` | FFI smoke-test binary that links and calls into the Rust library on z/OS |

## Prerequisites

Standard zopen build prerequisites, plus:

- **`zopen-lop-lib`** — the LoP cross-compilation helper library shipped with
  `meta` (provides binary-safe transfers, GOFF validation, object retrieval
  and re-archiving). Override its location with `ZOPEN_LOP_LIB` if needed.
- **A reachable LoP cross-compilation machine** with:
  - IBM cross `rustc` (target `s390x-ibm-zos`) — see `LOP_RUSTC`
  - `llvm-ar` / `llc` from the matching rustcross LLVM — see `LOP_LLVM_BIN`
  - a rustup-installed `cargo` (the rustcross-shipped cargo binary requires
    `libcrypto.so.1.1`, which is not available on current LoP images)
  - a z/OS-targeting clang wrapper for C-building crates (`aws-lc-sys`,
    `ring`) — see `LOP_CC_ZOS`
  - **the z/OS crate overlay** at `~/rust_overlays` (see below)
- Passwordless SSH (`/bin/ssh`) from the z/OS build machine to the LoP
  machine. **Do not use `/bin/scp`**: on z/OS it corrupts binary files
  (IBM OpenSSH performs channel-level ASCII/EBCDIC conversion). The framework
  library uses `ssh cat`/base64 transfers with md5 verification instead.

All LoP settings are environment-configurable (`LOP_HOST`, `LOP_RUSTC`,
`LOP_CARGO`, `LOP_LLVM_BIN`, `LOP_CC_ZOS`, `LOP_CRATE_OVERLAY`, ...); see
`zopen-lop-lib` for the full list and defaults.

## The z/OS crate overlay

Upstream crates.io crates do not support z/OS. The LoP build machine must
carry patched versions of the following crates, referenced through a
`[patch.crates-io]` section added by `patches/Cargo.toml.patch`:

`libc` (IBM rust-libc fork, also packaged as the zopen `rustlibc` port),
`mio`, `socket2`, `tokio`, `zeroize`, `getrandom` (0.2/0.3/0.4), `ring`,
`aws-lc-sys`, `crc-fast`, `libloading`.

The overlay directory layout is documented in
`patches/README.md`. If your overlay lives elsewhere, adjust the paths in
`patches/Cargo.toml.patch` accordingly.

## Building

```bash
zopen build -vv
```

The build performs:

1. Clone + patch the source (`patches/Cargo.toml.patch`).
2. `zopen_init`: package the Rust sources, upload to LoP, run
   `cargo build --release --lib --target s390x-ibm-zos` (with
   `--ignore-rust-version`, since the cross rustc is 1.86-nightly), collect
   all GOFF objects (crate rlibs + staticlib + Rust std, codegen'ing std
   bitcode members via `llc`), retrieve them and re-archive with the z/OS
   `ar` into `lib/libqrmi_all.a`.
3. `zopen_build_all`: link the smoke-test binary on z/OS with
   `clang++` (libc++ is required by `aws-lc`/`ring` C++ objects), the
   `libunwind.x` binder side-deck (`_Unwind_*`), `zoslib`, and the
   framework-provided `zos_shims.o` (which maps the AIX-style socket names
   and `errno_location` used by the IBM libc fork to their z/OS LE
   equivalents), then run it.

Delete `lib/libqrmi_all.a` to force a fresh LoP rebuild.

## Notes and known limitations

- The `pyo3` (Python bindings) feature is disabled in this port.
- Upstream has no release tags beyond v0.13.4 while main is at 0.28.3, so
  the port builds the DEV line by default.
- The final statically-linked artifacts are large (~280 MB archive,
  ~150 MB binary) — Rust statically includes std and all dependencies.
- Report the AIX `#[link_name]` aliases (`nrecvmsg` etc.) in the IBM libc
  fork's z/OS module upstream; this port currently works around them with
  `zos_shims.o`.

# Documentation
Check the [zopen community](https://zopencommunity.github.io/meta/)
for more information.

# Contributing
See the [zopen contribution guide](https://github.com/zopencommunity/meta/blob/main/CONTRIBUTING.md).
