# P38 — World-space health bars and a quieter combat HUD

**Milestone** v1.1 · **Dependencies** P24–P28 · **Requirements** R08, R12, R26, R34. [Roadmap](../roadmap.md#path-to-version-11-release)

Ground players can read their own health beneath their avatar and aircraft health just above the visible plane. Each display has a small bar with current/maximum HP beside it. The operator can aim without a persistent sentence across the view.

## Work and acceptance

1. **A1 · Personal health.** Replace the fixed YOUR HEALTH panel with one local, world-anchored bar under the Ground avatar. At default full health the number reads `100/100`. Use replicated current and maximum health. Verify full health, damage, healing, a custom maximum, death and a fresh character. Check framing in third-person and indoor zoom on desktop and phone. Keep the bar legible without giving other players a marker through cover.
2. **A2 · Aircraft health.** Replace the fixed C-130 HEALTH panel with a bar above the moving aircraft for views that can see it. Read the round’s replicated Health and MaxHealth and scale the fill by their ratio. With shipped settings, test 1,000/1,000 for one Ground player and 1,000/9,000 on a damaged plane for nine Ground players. With a custom 10,000 HP maximum, verify that 1,000 HP displays as `1000/10000` with a 10% fill. Verify tracking during the orbit, concealment during Scatter and behind cover, and cleanup at destruction, role change and replay. In the operator’s inward-facing view, use a compact own-aircraft meter if health is needed there.
3. **A3 · Remove redundant copy.** Audit GroundCombatController, RoundPanel and ThermalCameraController in both desktop and touch modes. Remove the combined weapon-name, zoom, ammo, readiness and aim-instruction banner at both weapon selections. Record which other persistent labels duplicate controls or visible state and remove them. Use the active weapon control and concise ammo/reload or invalid-aim feedback where the player needs it. Retain the arrival timer, outcome and essential interaction prompts.
4. **A4 · Verify the playable view.** Test health binding, visibility, formatting and cleanup against real character and aircraft replacements. With two Studio clients check both roles, swap on replay and exercise firing, reload, healing and spectating. Capture matched desktop and phone views before and after. Check bar/text overlap, safe areas and reticle clearance with the avatar and aircraft at normal play distances.

Run the [project checks](../docs/testing.md). Update HUD tests that assert retired copy, and refresh player-facing HUD instructions and screenshots against the verified candidate.

## Completion record

No implementation or verification recorded.
