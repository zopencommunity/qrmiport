# qrmiport patches

## Cargo.toml.patch
Applied to the upstream `Cargo.toml` to enable z/OS cross-compilation on LoP:

1. `crate-type = ["staticlib", "rlib"]` — drops `cdylib` (linking on LoP is
   impossible; final link happens on z/OS).
2. Removes the optional `pyo3` / `pyo3-stub-gen` / `pythonize` dependencies and
   the `pyo3` feature (Python bindings are out of scope for the z/OS port).
3. Lowers `rust-version` to `1.86` (the IBM cross rustc is 1.86-nightly; the
   build uses `--ignore-rust-version` anyway, this silences cargo's MSRV check).
4. Adds a `[patch.crates-io]` section redirecting crates without upstream z/OS
   support to the z/OS-patched crate overlay on the LoP build machine
   (`~/rust_overlays/`): libc (IBM rust-libc fork), mio, socket2, tokio,
   zeroize, getrandom (0.2/0.3/0.4), ring, aws-lc-sys, crc-fast, libloading.

## Cargo.lock.zos
Known-good dependency lock file (not applied as a patch; the buildenv copies
it over `Cargo.lock` before transferring the source to LoP). It pins the
dependency versions that resolve against the z/OS crate overlay — the upstream
lock pins registry crates (e.g. libc 0.2.186 without z/OS support) and would
defeat the `[patch.crates-io]` overrides.
