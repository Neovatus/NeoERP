# Itqan assessment evidence

Supporting evidence for [the assessment and its limitations](../plan.md), captured on 2026-11-29. All 18 original files were copied byte-for-byte from the local visualization directory. [SHA256SUMS.json](SHA256SUMS.json) records their hashes; it excludes this index and the manifest itself.

## Review order

1. Inspect [light/dark logo sizes](logo-size-sheet.png) and [shipped icon sizes](shipped-icon-sheet.png). Use 100% image zoom for native pixel sizes; the explicitly labelled enlarged icon row is for pixel inspection. Individual `logo-light-*.png` and `logo-dark-*.png` files are also included.
2. Compare [the loader endpoint](loader-comparison.png), with the two full-resolution inputs in [logo-normalized.png](logo-normalized.png) and [loader-final.png](loader-final.png). [Loop frames](loader-frames.png) show discrete source geometry, not rendered animation playback.
3. Check [measurements.json](measurements.json) against [render.cjs](render.cjs) and the original brand sources in `NeoERP-App/docs/design/design-system/brand/`, relative to the workspace root. Recorded source hashes identify the assessed versions. The App revision and original dirty scope are recorded in the assessment.
4. Validate each finding separately. Geometric measurements and pixel differences do not prove recognition, optical preference, pronunciation or recall. The custom Lottie-to-SVG conversion is limited to the shapes/keyframes used here; it does not validate an official player or between-keyframe interpolation.

## Reproducing the render

The original script is preserved unchanged for provenance. It uses Node.js with `@resvg/resvg-js` **2.6.2** and `pngjs` **7.0.0**. Those dependencies were installed in temporary storage, not in the application.

For another machine, copy `render.cjs` to a scratch directory first. In that scratch copy, update the two dependency `require` paths and `base` (original brand directory). `out=__dirname` writes the generated files next to the script, so do not run it directly in this evidence folder if you want to preserve the recorded capture. Install the pinned dependencies in the scratch directory and run `node render.cjs` there. No application build is needed. Sheet labels use the machine's Arial font; label rasterization may differ across systems.

Compare source hashes before interpreting any changed measurements. A changed brand source means the rerun assesses a different version. The evidence is ready for review; no independent reviewer approval is claimed.
