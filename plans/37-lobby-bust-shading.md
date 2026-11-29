# P37 — Preserve the lobby bust’s shading after loading

**Milestone** v1.1 · **Dependencies** P20, P22, P36 · **Requirements** R24, R33. [Roadmap](../roadmap.md#path-to-version-11-release)

From the lobby spawn, the sculpt initially shows recognizable eyes, nose, chin and folds. The reported defect appears later, when those shadowed features wash out. Use the initial appearance as the visual reference.

## Work and acceptance

1. **A1 · Find the transition.** Record a fresh client join from a fixed lobby viewpoint through settled asset loading. Capture the good frame and washed-out frame with timestamps. Compare the native bust’s mesh/material bindings, textures, illumination and client effects across the transition. Record the trigger and the source that owns it. A material loading late is a hypothesis to test.
2. **A2 · Fix the responsible source.** Trace the affected bust parts from the [editable sculpt](../assets/blender/lobby-bust/README.md) through the [lobby assembly](../assets/imports/lobby-interior/README.md) to the runtime view. Apply the correction at the layer that causes the change. Regenerate affected exports, native assets and manifest records if authoring or import changes. Add a regression for the observed cause in the appropriate import or Studio client suite.
3. **A3 · Verify the settled result.** Repeat the same camera and lighting comparison on a fresh Studio client and after returning from a round. Record early and fully loaded frames, including representative differences between a lit cheek and the shadows under the brow and chin. Review the face from the spawn and up close. Verify the neighboring art and new pedestal still match their normal lobby appearance.

Run the [project checks](../docs/testing.md). Document the verified material or lighting rule and reproduction in the relevant asset or client guide.

## Completion record

No cause, fix or passing evidence recorded.
