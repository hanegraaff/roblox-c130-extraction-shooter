# P18 native review captures

Use this gallery to see what a Ground player looks like through the operator’s sights, both in the open and behind cover. Start with the white-hot captures. The following sections preserve earlier experiments so a reader can tell which appearance was accepted for the reviewed build.

The [plan completion record](../../../plans/18-game-rebalancing.md#completion-record) owns commands, source identities, results and delivery facts. These are actual local Studio captures with the controlled fixture scope described below. Captures alone do not establish multiplayer replication or release capacity.

## Current white-hot source 42ae28b

The [final host gate](42ae28b-host.json), [GitHub Verify #559](https://github.com/hanegraaff/roblox-c130-extraction-shooter/actions/runs/45311767803) and [170-script / five-pose preflight](42ae28b-source-preflight.json) pass. The [current native P18 report](42ae28b-native-p18.json) passes 11/11 with three initial actual clients, two after its intentional carrier departure, 193 server / 18 per-client smoke passes and authoritative cleanup. The [current native P05 report](42ae28b-native-p05.json) passes 8/8 with two actual clients and the same passing smoke baselines, including actual fire/flight and a one-howitzer Total opening observed by both clients. The [final independent verdict](42ae28b-independent-verdict.json) reports no material findings and records cleaned Edit state with all owned children, markers and fixtures removed.

The [native visual report](42ae28b-native-visual.json) verifies white targets and fully desaturated, darker scenery with readable terrain/building detail. The grade is saturation −1, brightness −0.02 and contrast −0.15. A tagged Waiting-avatar clone and a separate roof fixture exercise visibility; they are separate from actual multiplayer. Native rays agree with opaque-cover hiding and the earned Heavy opening. Native viewport is 1153×579; the [original capture manifest](42ae28b-capture-manifest.json) records 1920×964 rerenders, hashes and scope. Distinct orbit poses are not matched-scene comparisons.

| View | Original captures |
| --- | --- |
| Exposed white target against dark grayscale world | [30mm / 30°](42ae28b-captures/p18-42ae28b-white-exposed-30.jpg), [105mm / 40°](42ae28b-captures/p18-42ae28b-white-exposed-40.jpg) |
| Target hidden by opaque cover | [30mm / 30°](42ae28b-captures/p18-42ae28b-white-cover-30.jpg), [105mm / 40°](42ae28b-captures/p18-42ae28b-white-cover-40.jpg) |
| Target visible through an earned Heavy opening | [30mm / 30°](42ae28b-captures/p18-42ae28b-white-opening-30.jpg), [105mm / 40°](42ae28b-captures/p18-42ae28b-white-opening-40.jpg) |

## Rejected white-hot prototype 4be21e0

The first strict monochrome grade crushed terrain/building detail. Its [rejected review](4be21e0-grading-prototype.json) and [original capture receipts](4be21e0-grading-captures.json) remain historical. [Initial 30° view](4be21e0-grading-captures/p18-4be21e0-white-exposed-30.jpg) and [40° view](4be21e0-grading-captures/p18-4be21e0-white-exposed-40.jpg) show the defect. Temporary [A](4be21e0-grading-captures/p18-4be21e0-grade-A-experiment.jpg) / [B](4be21e0-grading-captures/p18-4be21e0-grade-B-experiment.jpg) experiments were not matched-camera comparisons or candidate acceptance. Final source-bound captures above establish the chosen grading.

## Earlier fixture source 01ed736

The [exact final host gate](01ed736-host.json) and [GitHub Verify #555](https://github.com/hanegraaff/roblox-c130-extraction-shooter/actions/runs/45308365596) pass. [Fresh preflight](01ed736-source-preflight.json) matches 170 scripts / five poses. The [native three-client P18 report](01ed736-native-p18.json) passes 11/11, with 193 server / 18 per-client smoke passes and the intentional carrier departure leaving two clients. It includes native wall/roof openings and replication using trusted accepted structural outcomes; actual gunship input/flight is a separate P05 gate. The [earlier failed selector report](feec2b1-p18-selector-failure.json) remains failed historical evidence. Production runtime is unchanged from the phone correction below.

## Phone correction source feec2b1

The [final host gate](feec2b1-host.json) passes 79 unit / 76 integration / 26 tooling / 58 asset cases. [Edit preflight](feec2b1-source-preflight.json) matches 170 scripts and five poses. The [failed native attempt](feec2b1-native-attempt.json) preserves the Assistant plugin-load failure; it supplies no passing evidence. After [user-controlled restart](feec2b1-restart-recovery.json), the [fresh phone/smoke proof](feec2b1-restarted-phone.json) passes 193 server / 18 client cases and actual Recenter center taps before/after resize, plus affected touch/zoom and cleanup. The [original phone capture](feec2b1-phone.jpg) supports presentation review; actual native event and hit geometry prove layout. Multiplayer acceptance remains separate in the completion record.

## Source 5522e88: thermal visibility and operator masking

The controlled target is a tagged clone of the local avatar while the player is in Waiting/solo Operator preview. A separate roof fixture supplies intact cover and an earned Heavy opening. Native ray checks accompany the rendered observations. The final phone Recenter layout was **not accepted** on this source; its actual button interior was outside the native viewport and is recorded as a defect.

The native camera viewport was 749×381. MCP capture rerenders at its own larger dimensions, listed in the [checksummed capture manifest](5522e88-capture-manifest.json). These images show colors and occlusion; native hit queries and actual input events determine button reachability.

| View | Captures |
| --- | --- |
| Exposed red target, muted terrain and dark backdrop | [30mm / 30°](5522e88-captures/p18-5522-exposed-30.jpg), [105mm / 40°](5522e88-captures/p18-5522-expose-40.jpg) |
| Target hidden by intact opaque cover | [30mm / 30°](5522e88-captures/p18-5522-cover-30.jpg), [105mm / 40°](5522e88-captures/p18-5522-cover-40.jpg) |
| Target visible through an earned Heavy opening | [30mm / 30°](5522e88-captures/p18-5522-opening-30.jpg), [105mm / 40°](5522e88-captures/p18-5522-opening-40.jpg) |
| Touch controls (capture alone cannot prove native layout) | [Phone capture](5522e88-captures/p18-5522-phone-controls.jpg) |

The [native review report](5522e88-native-review.json) records 190 server / 17 client smoke passes, actual touch directions and simultaneous aiming, two clearance lanes, visual checks and exact role cleanup. The final required multiplayer sessions remain separate from this single-client review.

## Earlier sources and failed evidence

- [894dc71 exposure capture](894dc71-captures/p18-exposed-30.jpg) preserves the bright outside-level backdrop and own-airframe obstruction found before the visual correction. [Operated report](894dc71-operated-review.json).
- [2c9ddf8 source parity and direction failure](2c9ddf8-source-parity-direction.json) preserves the reproduced reversed edge direction. Its [SDK startup attempt](2c9ddf8-sdk-startup.json) produced no passing multiplayer report.
- [1a4ced2 native recheck](1a4ced2-native-recheck.json) records corrected camera/late-surface behavior and the then-failing old-health outcome fixtures.
- [5522e88 rejected preflight](5522e88-rejected-preflight.json) preserves the stale-source run that was discarded after Rojo disconnected. It supplies no final-candidate acceptance.

Historical host summaries are [2c9ddf8](2c9ddf8-host.json), [1a4ced2](1a4ced2-host.json) and [5522e88](5522e88-host.json). A host pass does not replace any required native check.
