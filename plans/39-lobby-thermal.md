# P39 — Darken the protected lobby in the C-130 view

**Milestone** v1.1 · **Dependencies** P31, P36, P37 · **Requirements** R06, R22, R24, R35. [Roadmap](../roadmap.md#path-to-version-11-release)

The waiting lobby at the edge of the battlefield should read as a dark structure when the operator pans toward it. Keep the exterior silhouette recognizable and exposed Ground targets brighter than the scenery.

## Work and acceptance

1. **A1 · Establish a reference.** From repeatable orbital positions that show the lobby, capture both weapon zooms. Identify which visible lobby surfaces, lights or art cause the brightness. Use the [Sandbreak comparison](31-bunker-thermal-contrast.md) as a measurement example and tune the lobby against its actual surroundings.
2. **A2 · Apply and measure a local treatment.** Scope the correction to the lobby in the operator’s thermal view. Handle parts and materials that arrive after the view activates. At the same poses and zooms, compare before/after grayscale values on the bright lobby surfaces, nearby scenery and an exposed battlefield target. Review silhouette, openings and white-target readability. Verify native cover occlusion and protected lobby occupants.
3. **A3 · Verify isolation and cleanup.** Use two actual Studio clients to compare the operator’s dark exterior with the normal lobby interior, including the settled bust and red pedestal. Exercise role switch and replay. Add client regression coverage for restoration and late loading. Verify the server retains lobby protection and original physical properties.

Run the [project checks](../docs/testing.md). Record the selected lobby material treatment, poses, samples and side-by-side images in the asset guide and completion record.

## Completion record

No implementation or verification recorded.
