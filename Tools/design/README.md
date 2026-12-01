# Go native visual resources

`go-materials.html` is a self-contained snapshot of the approved GoModel material CSS. It produces static cartridge and console textures. The application never loads HTML or a WebView; live artwork, text, layout, gestures and navigation use Dora nodes.

Go's functional icons come from [Lucide](https://lucide.dev). The [icon manifest](../../Assets/Image/GoUI/icons.json) maps Go names to upstream names and records the pinned version, 24-unit canvas and 2-unit stroke width. To add an icon, edit this mapping and regenerate the meshes from the repository root.

```sh
npm ci --prefix Tools/design
npm run icons --prefix Tools/design
```

The generator expands Lucide’s SVG strokes with round joins and caps, merges overlapping strokes and triangulates the resulting outlines. It writes the [contours and triangles](../../Assets/Image/GoUI/icon-meshes.json), the [typed icon names](../../Assets/Script/Dev/Mobile/GoIconPaths.ts) and the [Lucide and Feather license notices](../../Assets/Image/GoUI/Lucide-LICENSE.txt). Rebuild the Mobile runtime scripts with Dora to update the generated Lua. At the requested size and tint, `GoIcon` uses a native `DrawNode` to draw the solid interior and fade coverage across one display pixel along each contour, including holes.

`Mobile/Motion.ts` supplies shared centered press feedback, leaving native touch bounds unchanged and resuming from the current animated value. Feed dragging uses the live card pose, 230ms cancellation, 280ms of alignment followed by a 280ms straight slide behind the slot opening, and a 180ms seated hold before launch. System reduced-motion skips decorative transforms.

The cartridge is 236 × 308 logical pixels with a 24 px transparent shadow margin. Textures are exported at 3×. The live cover rectangle is (26, 59, 184, 167) in top-left HTML coordinates, or (26, 82, 184, 167) in bottom-left Dora coordinates.

To regenerate, serve the repository on localhost port 4182 and use Playwright CLI from the repository root:

```powershell
python -m http.server 4182 --bind 127.0.0.1
# In another terminal:
npx --package @playwright/cli playwright-cli -s=go-materials open http://127.0.0.1:4182/Tools/design/go-materials.html
npx --package @playwright/cli playwright-cli -s=go-materials run-code --filename Tools/design/export-go-materials.js
```

The export driver is a Playwright function expression: retain its form without a trailing semicolon.

Go uses the bundled Sarasa Mono SC Regular for headings, body text, inputs and code.
