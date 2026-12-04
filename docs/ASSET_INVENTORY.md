# Source Asset Inventory

Inventory observed in the repository's original `main` tree when the rebuild branch was created. All listed GLB sources are retained in the rebuild branch.

## GLB vehicle / environment sources

| Source file | Catalog mapping |
|---|---|
| ` یوز اسپرت .glb` | یوز اسپرت |
| ` یوز تیونینگ .glb` | یوز تیونینگ |
| ` شاهین .glb` | شاهین |
| ` عقاب طلایی .glb` | عقاب طلایی |
| ` لاک پشت .glb` | لاک‌پشت |
| ` زنبور  (1).glb` | زنبور |
| ` مگس .glb` | مگس |
| ` پشه .glb` | پشه |
| ` کرکس .glb` | کرکس |
| ` گراز .glb` | گراز |
| ` کوه .glb` | کوه |

Each of these source files had a matching Godot `.glb.import` sidecar and a similarly named PNG texture in the root at inventory time.

## Other large root files

The repository also contains large files with `.js` extensions, including `yuz.js`, `yuzT.js`, `zanbour.js`, `aghrab.js`, `ahu.js`, `gorg.js`, `khers.js`, `morche.js`, `nahang.js`, `palang.js`, and `snowp.js`. Their contents and actual runtime role have not yet been validated. Do not rename, delete, or assume they are ready-to-import Godot assets until inspected.

## Required validation before production use

For every GLB:
1. Import in the target Godot 4 editor.
2. Confirm no missing textures/materials.
3. Inspect forward/up orientation and origin.
4. Measure dimensions and normalize vehicle scale.
5. Inspect mesh/material complexity and Android memory cost.
6. Create collision and LOD resources appropriate to gameplay.
7. Confirm the model is a vehicle asset before adding it to the drivable vehicle list.

The current garage attempts to load catalog GLBs directly. It does not yet certify their visual quality, scale, or suitability for driving physics.
