# P38 — World-space health bars and a quieter combat HUD

**Milestone** v1.1 · **Dependencies** P24–P28 · **Requirements** R08, R12, R26, R34. [Roadmap](../roadmap.md#path-to-version-11-release)

Use simple, unobtrusive bars for health, ammunition, and weapon readiness. Ground players see their own health beneath their avatar and aircraft health just above the visible plane. The operator can aim without a persistent weapon banner. Keep text for actions, phase changes, results, and brief feedback the player needs.

## Work and acceptance

1. **A1 · Personal health.** Replace the fixed YOUR HEALTH panel with one local, world-anchored bar under the Ground avatar. Scale the fill with replicated current and maximum health. At default 100 of 100 HP the bar is full. Verify damage, healing, a custom maximum, death and a fresh character. Check framing in third-person and indoor zoom on desktop and phone. Keep the bar legible without giving other players a marker through cover.
2. **A2 · Aircraft health.** Replace the fixed C-130 HEALTH panel with a bar above the moving aircraft for views that can see it. Read the round’s replicated Health and MaxHealth and scale the fill by their ratio. With shipped settings, test full fill at 1,000 of 1,000 HP for one Ground player and one-ninth fill at 1,000 of 9,000 HP for nine Ground players. Verify 10% fill at 1,000 of a custom 10,000 HP maximum. Verify tracking during the orbit, concealment during Scatter and behind cover, and cleanup at destruction, role change and replay. Give the operator a compact own-aircraft meter for the inward-facing view.
3. **A3 · Ammunition and readiness.** Audit GroundCombatController, RoundPanel and ThermalCameraController on desktop and touch. Replace persistent health values, weapon ammunition and cooldown or reload text with simple bars. Keep ammunition and readiness visually distinct through placement and appearance, and show them near the active weapon or its controls. Remove the combined weapon-name, zoom, ammo, readiness and aim-instruction banner at both operator selections and any labels that duplicate visible controls or state. Verify ammo depletion, reload progress and completion, independent weapon readiness through switching, and brief actionable feedback where needed. Retain the arrival timer, outcome and essential interaction prompts.
4. **A4 · Verify the playable view.** Test health binding, visibility, formatting and cleanup against real character and aircraft replacements. With two Studio clients check both roles, swap on replay and exercise firing, reload, healing and spectating. Capture matched desktop and phone views before and after. Check bar/text overlap, safe areas and reticle clearance with the avatar and aircraft at normal play distances.

Run the [project checks](../docs/testing.md). Update HUD tests that assert retired copy, and refresh player-facing HUD instructions and screenshots against the verified candidate.

## Completion record

No implementation or verification recorded.
