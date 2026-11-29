# Prepare and verify a Roblox release

Use this checklist to prepare a candidate from Git, verify its destination and test the published version. P40 tracks the integrated v1.1 candidate. The P12 handoff records the earlier implementation closeout and its outstanding release checks. [Local setup](../README.md#set-up-locally) · [v1.1 release record](../plans/40-v1-1-release-candidate.md#completion-record) · [P12 handoff](../plans/12-mvp-release.md)

The checks below are unverified for a future named release and apply when that release is requested. Closeout and source integration grant no new publication authorization; use only authorization that covers the actual candidate, place and audience.

| Future release check | Evidence at legacy closeout |
| --- | --- |
| Exact publication/version and destination audience | Unverified for a future candidate |
| Platform access, asset permissions and live asset loading | Unverified for a future candidate; recheck its actual destination |
| Real 6- and 10-player capacity/outcome sessions | Unverified |
| Live frame-time, latency and convergence workload | Unverified |
| Live 30-minute retained-memory/replay soak | Unverified |

## Prepare the candidate from Git

Use a clean checkout of the selected candidate commit with the repository history
available for asset provenance. Run both commands from the repository root.

```sh
python3 scripts/setup.py
python3 scripts/prepare_release.py
```

The command runs `scripts/verify.py`, checks the runtime script sources in both
Rojo builds against the checkout and matches the release's cloud asset IDs to
the committed asset records. On success, `build/release-receipt.json` records
the commit and tree, build SHA-256s, tool and dependency pins, manifest and asset
inventory. The Vesper, Salt Flats, Sandbreak, Prism Seedship and furnished lobby
inventories use separate builds of their native models and the Git-managed
import receipts. Retain the release receipt and host log with the exact
candidate. Keep the generated place files in local or CI artifact storage.

Open `build/tests.rbxlx` as a separate local Studio test document or sync the
candidate to the existing test document with `test.project.json`. Collect fresh
engine and multiplayer reports for the candidate. For v1.1, exercise lobby
deployment, both combat views and timer replay together on two actual Studio
clients. Keep the test build local. The upload candidate is `build/game.rbxlx`,
built from `default.project.json` with a shipped default of two eligible players,
a 120-second lobby countdown and 600 seconds of combat. The live destination
may have an applied preset. [Studio evidence](testing.md#studio-execution-and-evidence) · [Combined v1.1 playtest](testing.md#verify-the-v11-candidate-together)

Use the two stable filenames above for every candidate. Keep one game document and one local test document open with their matching Rojo connections. Track candidates with source commits, build hashes and Roblox versions. The earlier one-off P26 filenames are historical snapshots.

Before upload, confirm the open game document received the candidate through Rojo. A build on disk does not update an already-open Studio document. Reconnect sync or reopen the same `build/game.rbxlx` after preserving unsaved work. Compare its scripts and world with the tested candidate before publication.

For the painted C-130 candidate, run this in the open game document's command bar in Edit. It reads the loaded document and catches a stale game window before upload.

```luau
local storage = game:GetService("ServerStorage")
local skin = storage.Assets:FindFirstChild("C130PaintedSkin")
assert(skin and #skin:GetChildren() == 3, "Load the painted C-130 release build")
assert(not storage:FindFirstChild("DevelopmentSettings"), "Use the game mapping")
```

## Verify the destination and prepare rollback

1. Record the candidate commit, release SHA-256, manifest fingerprint, owner
   and exact experience, universe ID and place ID in that release’s evidence. Confirm
   the place in the experience's **Places** list in Creator Dashboard and
   check that its maximum player count is ten. Verify the desired access mode
   and the permitted tester group. [Configure games and places](https://create.roblox.com/docs/projects/configure-experiences), [place capacity](https://create.roblox.com/docs/reference/engine/classes/Players#MaxPlayers)
2. Use the receipt's full mesh, texture and audio inventory to check moderation
   and use permissions for the destination experience under that owner. Use
   Creator Dashboard's asset permissions for restricted assets and confirm each
   required grant or open-use status. Record the inventory checked and unresolved
   IDs. Handle an absent grant with the asset owner before publishing.
   [Asset privacy](https://create.roblox.com/docs/projects/assets/privacy), [audio assets](https://create.roblox.com/docs/audio/assets)
3. Record the currently known-good published version and its source or retained
   build hash, along with the audience settings. Keep a copy of the known-good
   build or confirm it is available in Version History. For a first publication,
   record the plan for closing playtest access if the smoke checks fail.
   [Version History](https://create.roblox.com/docs/projects/version-history)
4. Record the live preset before changing anything. The lobby’s **Balance**
   panel shows the active name under **Live in game** and the **Live revision**
   under **Settings → Game & lobby**. Use the active minimum, lobby and combat
   durations and health values for smoke-test expectations. Retain the previous
   preset as part of rollback if the release changes balance. [Balance presets](balance.md#change-a-setting)
5. Record explicit authorization that covers this candidate, place and audience
   before publication. If it is missing, retain the prepared candidate and the
   local evidence. Use Playtesters access only when authorized for the named
   audience. [Publish and set playtest access](https://create.roblox.com/docs/production/publishing/publish-games-and-places)

## Publish and smoke-test the exact build

Recheck the release file's SHA-256 immediately before publication. Use the existing game document once it matches that
artifact, or open `build/game.rbxlx` if needed, and publish to the authorized
place. Enter the candidate commit in the version notes. Use Studio for the
Outpost's `SurfaceAppearance` instances because the Open Cloud place publishing
guide lists limitations for that type. [Studio publishing](https://create.roblox.com/docs/production/publishing/publish-games-and-places), [Open Cloud place publishing limitations](https://create.roblox.com/docs/cloud/guides/usage-place-publishing#limitations)

Confirm the published version in the target place's Version History and record
the version, timestamp and authorized play link. Join a fresh Roblox server and
confirm the running place/version and expected audience. Use the running server
version where available to distinguish new servers from those already running an
older build. [Running place version](https://create.roblox.com/docs/reference/engine/classes/DataModel#PlaceVersion)

- Confirm an authorized tester can join and walk in the lobby while the group
  gathers. Check that the test panel and development fixtures are absent.
- When the lobby meets the applied preset’s minimum, verify the group can deploy
  with one C-130 operator and the remaining players on Ground.
  Check the Outpost exterior, rooms and panel stages for loaded meshes and
  textures, and check the in-game audio cues and asset-load errors under the
  target experience. Save the observed client/device and error results.
- For v1.1, gather the number of players required by the applied preset. Check
  the settled lobby bust and pedestal. Have one eligible player press **Deploy
  Now** and check the whole group advances through Scatter and aircraft arrival.
  Verify the Ground and aircraft bars, reduced HUD and lobby contrast in both
  thermal sights. Finish the round and let the replay timer deploy the group
  again. Record both rounds and the published version. [v1.1 acceptance](../plans/40-v1-1-release-candidate.md#acceptance)
- If the build fails smoke or has a material gameplay or replication defect,
  follow the recorded rollback. Restore the known-good place version, publish
  the restored version to the authorized destination and verify it from a fresh
  server. Existing servers may still run the superseded version. Record the
  restored version, resulting published version and follow-up smoke.
  [Restore a prior version](https://create.roblox.com/docs/projects/version-history#restore-to-a-previous-version)

## Verify the public listing

For a public launch, record the current title, description, icon and thumbnail ordering for rollback. Apply the owner-approved copy and media to the authorized start place in Creator Dashboard. After moderation, open the live experience detail page on desktop and phone and confirm the title, lead image, carousel order and framing. Save the observed result with the release evidence. [Listing package and slot guide](listing/README.md) · [Public release plan](../plans/35-public-launch.md)

## Run the 6- and 10-player acceptance sessions

Run with six and with ten connected Roblox player clients in the same server
for each cohort. A round can deploy as soon as two players are present after
the lobby wait. If that happens while the group is joining, let the setup round
end and keep the full group connected. Start measured rounds at the desired
roster size, with one operator and everyone else on Ground. Repeat each
of the three outcome paths at each full roster size, keeping the roster connected
through Results and reset.

D75 waived the dedicated late-join exercise for the historical P12 candidate.
When a future acceptance run includes this exercise, start a round with space
for a fresh participant and add that participant after deployment. Record
the client counts before and after the join. The late joiner must remain a
spectator without active equipment or a round life until the next lobby. D59
covers the same-identity reconnect exclusion.

| Exercise | Expected observations |
| --- | --- |
| Aircraft destroyed | Record the candidate’s balance preset. With the current defaults, maximum health is 1,000 × deployment Ground players, excluding the operator, a direct rocket removes 150 and an M-7 hit removes 5. For a tuned build, verify the equivalent values from the round’s preset. Check that maximum health stays fixed through departures and damage is capped at remaining health. Continue until exactly one Ground win commits. Recover a launcher with a teammate after a drop or carrier loss, preserving reload timing. |
| Ground eliminated | The C-130 wins once when the last life is lost. Check that eliminated players return to the protected lobby and can enter and exit spectating at the theater TV. Reinforce both weapons' readiness checks by switching between them during reload. |
| Timeout | Let the normal round deadline expire with a living Ground player and an intact aircraft. Confirm the C-130 win and timeout reason on all clients. |
| Terrain, controls and cover | Walk the usable floors/routes in Salt Flats, Vesper, the Outpost and Seedship, reach all four launchers and check the Outpost’s interior camera entry and exit. Use both weapon zooms with directional panning across square edges/corners, immediate reversal and independent aim. Check thermal and shot occlusion around an intact panel and through a real opening. |
| Progressive destruction | Check the recorded preset’s panel thresholds. With shipped defaults, one direct 105mm hit must remove a registered panel completely. Use a fresh panel to show Light damage, a Heavy opening at one earned 30mm second and Total at two, including persistent credit across an interruption. Check that paused time earns no credit and actual fragments fall. Exercise the starting shelter as well as multi-story cover. |
| Reset and replay | Confirm the same winner and reason on all clients. After Results, check lobby control, intact terrain and panels, cleared debris, restored aircraft and equipment readiness, and one fresh launcher at each of the four anchors at the next deployment. |

Record source/build and place version, actual counts, anonymous role labels,
device and input types, observed results and deviations. Keep participant names,
account IDs, private server access codes and unredacted roster captures out of
Git. Update the player README with the verified play link, audience, tested
devices and known limitations after live verification.

## Measure the live 10-player workload

Use the [release budgets](testing.md#objective-release-budgets). Pin the operator
and Ground desktop render viewport to 1920×1080, record graphics quality and keep
the clients in comparable foreground conditions. Run five loaded minutes with
both gunship weapons, rifles, rockets, progressive panel openings and concurrent
fragments. Record the load and actual client count. Measure p95 client frame time
against 33.3 ms in each role and server frame time against 16.7 ms. Record exactly
which timing the tool reports, the sample count, capture coverage and gaps.

This run includes P19's deferred client frame-time check under D99. Both roles
must meet 33.3 ms p95 on the named release candidate. The last local two-client
gameplay profile measured 67.3 and 67.5 ms p95. Studio's controls reproduced the
slow cadence with effects off and while looking at empty sky. If a live test
misses the budget, compare the frame interval with render CPU and GPU samples
from the affected role and record client visibility and the effects setting.
[P19 local pacing evidence](../plans/19-weapon-impacts.md#client-frame-pacing-and-release-deferral)

The desktop client MicroProfiler can write frame dumps. An editor can capture
short server dumps from the live Developer Console. Plan capture windows across
the full workload or arrange full-duration frame collection before the session.
A short dump can diagnose a spike. Claim the workload p95 only with adequate data
covering the five minutes. [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler), [live diagnostics](https://create.roblox.com/docs/performance-optimization/identify)

Warm up the actual server and clients, then run at least 30 loaded minutes
through repeated matches and resets. Compare retained memory at equivalent lobby
checkpoints after warmup and each reset on the same processes. Record the samples,
percent growth and trend against the 10% limit. Use Developer Console memory
categories and observed game-owned resource counts to distinguish engine caching
from uncollected game state. Record missing measurements and replication defects
with their conditions. At comparable live reset points, check that observable
aircraft, launcher and debris state returns to baseline. [Developer Console](https://create.roblox.com/docs/studio/developer-console)

Record live latency and convergence around shared events at the release latency
target. Capture the ping source and readings, round and action, agreement across
clients, and any duplicate damage or result. The historical local P11 fixtures remain reproducible from their recorded source revision; their selector rejects on current source. Any future current-source cleanup/latency automation needs its own validated fixture. Keep local results tied to their Studio environment and live results tied to the named release. [P11 workloads](testing.md#run-the-p11-performance-harness)
