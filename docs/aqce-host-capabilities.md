# AQCE host capability boundary

LKF may expose **host-side** facts relevant to local quantum simulators and compilers: CPU architecture/features, available memory, compiler/toolchain identity, and accelerator runtime/device metadata when those facts are already available through safe read-only probes.

LKF does not expose a quantum processing unit merely because a provider SDK is installed, and it does not implement quantum circuit execution or remote-provider credentials.

## Capability classes

- `host.cpu`: architecture and validated CPU feature flags.
- `host.memory`: memory capacity/availability where the caller is authorized to inspect it.
- `host.gpu`: GPU model/runtime facts only when obtained from existing trusted host inventory.
- `simulator.runtime`: optional local simulator/toolchain presence and version.
- `qpu.remote`: provider-side capability reported by an AQCE provider adapter; never inferred from kernel or host state.

Keep host facts separate from remote QPU facts. Unknown means unknown, not supported.

## Safety

The initial AQCE integration is documentation and contract work only. Do not install packages, build kernels, load modules, change kernel configuration, query remote providers, or modify the host. Any future host probe must be explicit, read-only, bounded and redacted.
