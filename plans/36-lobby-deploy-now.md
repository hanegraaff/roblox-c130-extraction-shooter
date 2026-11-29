# P36 — Lobby intermission and Deploy Now pedestal

**Milestone** v1.1 · **Dependencies** P21–P24, P26 · **Requirements** R01–R04, R24, R25, R32. [Roadmap](../roadmap.md#path-to-version-11-release)

When the second eligible player arrives under the default preset, both see the intermission clock. They can wait for others or walk to the wall opposite the bust and press a large red domed button on a pedestal to leave early. The proposed voting rule is unanimous. The countdown still deploys eligible players automatically at expiry.

## Work and acceptance

1. **A1 · First match and replay.** Route both through one server-owned countdown in MatchService. Below the configured minimum show the waiting count. On reaching the minimum, capture the saved intermission duration and replicate one deadline. Additional joins above the threshold keep that deadline. Falling below the threshold clears votes and timer. Regaining it starts a full countdown. Exercise the default two, a higher minimum, live minimum edits, duration edits during a running countdown and replay in MatchService and balance integration tests. Show results at commit even while waiting for players.
2. **A2 · Early deployment.** At the pedestal, show Deploy Now and a compact ready count. Let each eligible player cast or withdraw their own vote. The server validates phase, intermission identity, eligibility and proximity. Count distinct current voters and update the denominator on joins and departures. Recheck unanimity or expiry, eligible population and map readiness when locking the roster. Exercise a late third arrival, withdrawal, disconnect, duplicate or stale input, and a last vote on the expiry tick. In each successful case enter deployment exactly once. Keep normal Scatter and aircraft arrival gates.
3. **A3 · Editable, integrated art.** Add the pedestal to the [lobby Blender scene](../assets/blender/lobby-interior/waiting-lobby.blend) and its reconstruction scripts. Place the red mushroom cap on a contrasting base at avatar reach against the opposite wall. Update the assembly catalog, GLB export, native Roblox import, interaction anchor, collision, manifest hashes and affected import tests. Rebuild both managed places from a clean checkout. Verify the installed model faces the room, the prompt aligns with the cap, and two avatars can reach it without blocking spawn or either doorway. [Lobby import workflow](../assets/imports/lobby-interior/README.md)
4. **A4 · In play.** Use two actual Studio clients to observe the same countdown, cast one vote each at the model and deploy early. On replay let the timer expire without votes. Verify protected lobby return, fresh votes, one operator, and synchronized Scatter. Operate the interaction with keyboard and touch. Capture the installed pedestal and its placement relative to the bust.

Run the [project checks](../docs/testing.md). Update the player guide, balance guide, round-state timing contract and affected P23/P26 regression scenarios for the new trigger. Record commands, candidate revision, client reports and asset provenance here during implementation.

## Completion record

No implementation or verification recorded.
