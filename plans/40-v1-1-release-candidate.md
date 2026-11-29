# P40 — Qualify the version 1.1 release candidate

**Milestone** v1.1 · **Dependencies** P36–P39 integrated on one revision · **Requirement** R36. [Roadmap](../roadmap.md#path-to-version-11-release)

## Acceptance

1. **A1 · Reconstruct the candidate.** From a clean checkout, run the [full project checks](../docs/testing.md) and rebuild the standard game and test places. Record commit, build hashes, asset manifest revision, preset, test counts and production isolation.
2. **A2 · Play the combined changes.** Run two actual Studio clients on that revision. Start at the minimum, inspect the fully loaded bust and pedestal, have one player press Deploy Now while the other waits, and verify both deploy and reach aircraft arrival. Verify the two health bars, reduced HUD and operator lobby contrast at both zooms. Return to the lobby, swap roles and deploy by timer on replay. Include desktop and phone captures and reference the individual feature records. Resolve candidate regressions and repeat the affected checks.
3. **A3 · Prepare release and rollback.** Summarize player-visible changes and record the candidate, prior restorable production version, compatible asset references, preset and any outstanding live checks. Follow the [release runbook](../docs/release.md) for the selected audience. Publication requires owner authorization for the named experience, place and audience. When authorized, verify a fresh Roblox-client join, deployment, presentation and replay on the published version and record its version ID. Public access also requires [P35 qualification](35-public-launch.md).

## Completion record

No candidate verification or publication recorded.
