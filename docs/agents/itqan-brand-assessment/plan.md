# Itqan brand assessment

| Field | Checkpoint |
| --- | --- |
| Identity / owner | Itqan evidence review; the assessment session owns this record and its supporting evidence only. Existing brand ownership is unchanged. |
| Scope / approval | Jabran requested measurement of the previously stated design concerns (2026-11-29), inclusion of supporting evidence for reviewer validation, and a PR with a complete description. Commit and publish this assessment folder only; no redesign or source-asset edits. |
| Stage / status | Assessment and evidence published in [draft PR #1](https://github.com/Neovatus/NeoERP/pull/1), `codex/itqan-brand-assessment` → workspace `master`; assessment commit `d6a3000`. Reviewer validation remains pending. No brand acceptance decision made. |
| Allowed writes | This checkpoint; its `evidence/` directory; temporary rendering tools and captures; scoped Git branch/commit and PR metadata. |
| Evidence | App HEAD `4d712f07d933fbfe6b4ec80b601713cf663b1cc4`, branch `design/itqan-icon-78`; unrelated dirty `iosApp/iosApp.xcodeproj/project.pbxproj` left untouched. |
| Progress | Read brief, original SVGs and loader source; viewed prior phone-light/desktop-dark sign-in captures. Rendered original full logos offline at 96/128/192/256/384 px in light/dark; inspected shipped desktop PNGs at 16/32/48/64/128 px. Compared source-derived loader frame 36 with the translated original SVG. No app tests re-run. |
| Checks | Measured SVG x-height, guide stroke and i-to-t gap; inspected native-size and enlarged pixels; compared final-frame geometry on a common 704×640 raster. Publication checks passed: 18 evidence hashes, five source hashes, local document links, script syntax and staged whitespace. App status still only the pre-existing unrelated Xcode project edit. |
| Findings | Confirmed: 16px icon merges fine ring/crosshair details. Larger full-logo guide competition not supported by the reviewed renders. Separate reading of “i” and “tqan” remains a reader-test hypothesis. No demonstrated optical-balance defect. Loader endpoint closely matches source logo, not pixel-identical. Tagline breadth is an editorial question, not a measured usability failure. |
| Limits | No unfamiliar-reader study, physical-device test or trademark review. Source-based loader inspection is not official-player validation. |
| Resume point | Evidence copied locally for the reviewer: all 18 original evidence files verified byte-for-byte, with SHA-256 manifest and review instructions. Reviewer can validate the recorded findings; no independent validation is claimed yet. Optional reader study and live player/device validation remain separate, not performed or scheduled. |

## Evidence and dispositions

Evidence is now included in [evidence/](evidence/README.md), alongside this assessment. Start with the [review instructions](evidence/README.md). The original local visualization copies remain unchanged.

- [logo-size-sheet.png](evidence/logo-size-sheet.png): original black/white SVG renders. At 96px wide the letter x-height is 13.33px and guide stroke 0.40px at 1× raster density. Guides visually remain secondary. Earlier concern that guides compete with the name is withdrawn for these reviewed sizes/backgrounds.
- [shipped-icon-sheet.png](evidence/shipped-icon-sheet.png): native shipped PNGs plus nearest-neighbour enlargements. Fine detail visibly merges at 16px; 32px retains the overall structure; 48px and above resolve more detail. This is visual inspection, not measured recognition success. The brief already acknowledges the 16px compromise, so this is a known limit rather than a newly discovered spec violation.
- Full-logo i stem is 3× the letter x-height; i-to-t gap is 7.03px at 96px total width. These establish proportions, not whether unfamiliar readers reliably say “Itqan”. No justified spacing redesign follows from geometry alone.
- [loader-comparison.png](evidence/loader-comparison.png): original SVG translated to the loader canvas versus source-derived final frame. At 704×640, 0.418% of pixels differ at all; mean grayscale-channel absolute difference is 0.052/255. Small differences remain, including rounded coordinates and a polygonal ring. This supports endpoint continuity, not official-player behaviour or motion smoothness.
- [loader-frames.png](evidence/loader-frames.png): discrete source-keyframe geometry only. Loop declared duration 3.7s; finish composition 37 frames at 30fps (1.233s, last sampled keyframe 1.2s).
- [measurements.json](evidence/measurements.json): arithmetic, pixel comparison and source SHA-256 values. [render.cjs](evidence/render.cjs): original rendering script, preserved byte-for-byte, including original machine-specific paths (see review instructions before rerunning). No source assets changed.

Method limits: screenshots from previous work are not a new application run. Pixel fidelity cannot establish brand recall, pronunciation, perceived mastery, or suitability across business sectors. No trademark search, consumer study, physical-device trial, or official Lottie playback was performed. No independent review is claimed.
