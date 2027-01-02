# Integration notes

V2 preserves the current StarClan world transform:
`world.x=(1240+(local.x-0.35)*155)/32`
`world.z=(552+local.z*139)/32`
`world.y=local.y*3.05+0.05`

Use the same ship root transform; do not add a second scale or offset.

V2 creates:
- a continuous station-lofted fuselage with top, side and keel surfaces;
- beveled cross-section shoulders;
- swept trapezoid wings whose roots are sampled from the fuselage width function;
- separate folded edge strips.

Suggested tuning order:
1. Top orthographic silhouette.
2. Wing root attachment.
3. Nose/engine taper.
4. Side depth and underside.
5. Texture scale and panel density.
6. Zoom transition.

Keep the existing V1 code and scene as rollback. V2 has not been runtime-tested.
