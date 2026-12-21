#!/usr/bin/env bash
# Regression tests: unsupported architectures must be rejected before side effects.

set -euo pipefail
LKF_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT
export LKF_COLOR=0
export MAKE_MARKER="${TMP}/make-invoked"
mkdir -p "${TMP}/bin" "${TMP}/kdir" "${TMP}/src"
cat > "${TMP}/bin/make" <<'EOF'
#!/usr/bin/env bash
: > "${MAKE_MARKER}"
exit 99
EOF
chmod +x "${TMP}/bin/make"
export PATH="${TMP}/bin:${PATH}"

pass=0
fail=0
check_rejected() {
    local name="$1"
    shift
    rm -f "${MAKE_MARKER}"
    if "$@" >/dev/null 2>&1; then
        echo "FAIL: ${name} (unexpected success)"
        fail=$((fail + 1))
    elif [[ -e "${MAKE_MARKER}" ]]; then
        echo "FAIL: ${name} (make was invoked)"
        fail=$((fail + 1))
    else
        echo "PASS: ${name}"
        pass=$((pass + 1))
    fi
}

check_rejected "config_apply rejects unknown arch before make" \
    bash -c 'source "$1/core/lib.sh"; source "$1/core/detect.sh"; source "$1/core/config.sh"; config_apply "$2" defconfig desktop sparc "" gcc 0 none' _ "${LKF_ROOT}" "${TMP}/src"

check_rejected "config generate rejects unknown arch" \
    bash -c 'source "$1/core/lib.sh"; source "$1/core/detect.sh"; source "$1/core/config.sh"; config_cmd_generate --source defconfig --arch sparc' _ "${LKF_ROOT}"

check_rejected "Kbuild module rejects unknown arch before make" \
    bash -c 'source "$1/core/lib.sh"; source "$1/core/detect.sh"; source "$1/core/kbuild.sh"; kbuild_cmd_module --kdir "$2" --src "$3" --arch sparc' _ "${LKF_ROOT}" "${TMP}/kdir" "${TMP}/src"

check_rejected "Kbuild info rejects unknown arch" \
    bash -c 'source "$1/core/lib.sh"; source "$1/core/detect.sh"; source "$1/core/kbuild.sh"; kbuild_cmd_info --arch sparc' _ "${LKF_ROOT}"

check_rejected "build entry rejects unknown arch before dependency/download stages" \
    bash -c 'source "$1/core/lib.sh"; source "$1/core/detect.sh"; source "$1/core/build.sh"; build_main --arch sparc --version 6.12.1 --install-deps' _ "${LKF_ROOT}"

echo "Results: ${pass} passed, ${fail} failed"
[[ "${fail}" -eq 0 ]]
