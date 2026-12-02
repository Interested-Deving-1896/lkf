# Kernel ecosystem integration contract

## Purpose
LKF is the shared distribution- and architecture-aware kernel build framework for LiqXanMod, Liquorix Unified Kernel, and XanMod Unified Kernel. It owns generic build mechanics; kernel projects retain ownership of upstream identities, patch policy, configuration, release policy, and product-specific validation.

## Responsibility boundaries
- LKF: source acquisition or supplied-source builds, toolchain selection, configuration, patch application, compilation, packaging, image operations, and build-stage reporting.
- Kernel projects: upstream tracking, patch provenance and ordering, kernel-specific configuration, compatibility policy, performance baselines, and release decisions.
- LKM: post-build host-side discovery and kernel lifecycle operations. LKF must not install a kernel on a CI host as a side effect of a package build.
- Assurance: independent tests, security checks, reproducibility evidence, performance comparisons, and acceptance decisions. A successful compile is not proof of correctness.

## Integration contract
1. Prefer declared remix/profile descriptors as inputs. Keep each kernel project's profile and patch series authoritative in that project.
2. Pass explicit source, version, architecture, compiler, configuration, patch, output, and build-directory values. Never infer release identity from the runner host.
3. Use a disposable workspace and isolated output directory for every build.
4. Preserve source commit, patch-series digest, configuration digest, toolchain versions, build command, and artifact checksums in a machine-readable build manifest.
5. Keep installation disabled in CI. Package/image creation may run in CI; bootloader updates, package installation, and reboot operations require a separate explicit host-side action.
6. Treat LKF as an optional backend until each kernel project has equivalent build and test coverage. Do not silently replace an existing production build path.
7. Pin LKF to a reviewed tag or commit for release builds. Floating main is development-only.

## Project-specific adapters
- LiqXanMod: first prove LKF can consume the already-fetched hybrid source tree and exact ordered hybrid patch series. Keep the native build path authoritative until parity tests pass.
- Liquorix Unified Kernel: retain Liquorix upstream source resolution, distro packaging semantics, architecture matrix, and release validation. Its existing lkf-remix workflow is experimental, not proof of migration.
- XanMod Unified Kernel: retain XanMod patch provenance, distro/architecture config layering, BDFS integration, and package validation. Its existing remix workflow remains opt-in pending parity evidence.

## Required acceptance evidence
- descriptor/schema validation and dry-run output;
- build tests for supported architecture/toolchain combinations;
- patch applicability and ordering checks;
- package metadata, dependency, and installability checks in disposable environments;
- reproducible-build comparison where supported;
- boot/QEMU smoke tests where supported;
- performance/regression results against a declared baseline;
- SBOM, provenance, checksums, and signed release evidence where configured.

LKF does not decide whether an upstream patch should be accepted or whether an artifact should be released. Those decisions remain reviewable and evidence-driven.
