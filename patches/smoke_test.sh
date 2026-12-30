#!/bin/bash
# qrmi smoke test: run the FFI smoke-test binary that the port builds and
# installs. It exercises the qrmi C API surface linked against the Rust
# static library (status-code lookup + last-error reporting).
QRMI_SMOKE="$1"
[ -x "$QRMI_SMOKE" ] || { echo "SMOKE_TOTAL=1 FAIL (binary missing)"; exit 1; }
# Qiskit C/C++ env (LIBPATH for the qrmi lib + zoslib)
if [ -f "$(dirname "$QRMI_SMOKE")/../bin/qiskit-cpp-env.sh" ]; then
  . "$(dirname "$QRMI_SMOKE")/../bin/qiskit-cpp-env.sh"
fi
OUT=$(timeout 60 "$QRMI_SMOKE" 2>&1)
RC=$?
echo "$OUT"
# expects: "status code str: online" and rc 0
if [ $RC -eq 0 ] && echo "$OUT" | grep -q "online"; then
  echo "SMOKE_TOTAL=1 SMOKE_PASS=1"
  exit 0
fi
echo "SMOKE_TOTAL=1 SMOKE_PASS=0"
exit 1
