# P36 — Lobby intermission and Deploy Now pedestal

**Milestone** v1.1 · **Dependencies** P21–P24, P26 · **Requirements** R01–R04, R24, R25, R32. [Roadmap](../roadmap.md#path-to-version-11-release)

When the second eligible player arrives under the default preset, both see the intermission clock. Either player can walk to the pedestal against the wall opposite the bust and press its large red button. That single press ends the wait and deploys the whole eligible group. If nobody presses it, the group deploys when the countdown expires.

## Work and acceptance

1. **A1 · First match and replay.** Route both through one server-owned countdown in MatchService. Below the configured minimum show the waiting count. On reaching the minimum, capture the saved intermission duration and replicate one deadline. Additional joins above the threshold keep that deadline. Falling below the threshold cancels the countdown and disables the button. Regaining it starts a full countdown. Exercise the default two, a higher minimum, live minimum edits, duration edits during a running countdown and replay in MatchService and balance integration tests. Show results at commit even while waiting for players.
2. **A2 · Early deployment.** Enable Deploy Now as soon as the configured minimum is present. The first valid press ends the intermission for everyone, regardless of who arrived first. The server checks lobby phase, intermission identity, eligibility, proximity and current population. A press and timer expiry use the same deployment path. Lock the current eligible roster once the map is ready and the minimum still holds. Test one press with two and three players, a press below minimum, a departure during cleanup, duplicate or simultaneous presses, stale input and a press on the expiry tick. In each successful case enter deployment exactly once. Keep normal Scatter and aircraft arrival gates.
3. **A3 · Editable, integrated art.** Add the pedestal to the [lobby Blender scene](../assets/blender/lobby-interior/waiting-lobby.blend) and its reconstruction scripts. Place the red mushroom cap on a contrasting base at avatar reach against the opposite wall. Update the assembly catalog, GLB export, native Roblox import, interaction anchor, collision, manifest hashes and affected import tests. Rebuild both managed places from a clean checkout. Verify the installed model faces the room, the prompt aligns with the cap, and two avatars can reach it without blocking spawn or either doorway. [Lobby import workflow](../assets/imports/lobby-interior/README.md)
4. **A4 · In play.** Use two actual Studio clients to observe the same countdown. Have only the second arrival press the pedestal while the first stays across the room. Verify both deploy before expiry, with one operator and synchronized Scatter. After a protected lobby return, let the timer expire with neither client pressing and verify both deploy again. Operate the interaction with keyboard and touch. Capture the installed pedestal and its placement relative to the bust.

Run the [project checks](../docs/testing.md). Update the player guide, balance guide, round-state timing contract and affected P23/P26 regression scenarios for the new trigger. Record commands, candidate revision, client reports and asset provenance here during implementation.

## Completion record

No implementation or verification recorded.
