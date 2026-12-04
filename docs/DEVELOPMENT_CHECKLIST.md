# Rebuild validation checklist

## Before editing
- [ ] Confirm the active branch is `rebuild/godot-clean-foundation`.
- [ ] Inspect project files and existing asset inventory.
- [ ] Preserve all source GLB and texture assets.

## Godot validation
- [ ] Open the project in the target Godot 4 editor.
- [ ] Run `godot --headless --editor --path . --quit`.
- [ ] Run `godot --headless --path . --quit-after 5`.
- [ ] Review the GitHub Actions result; a workflow file is not proof that the workflow passed.

## Vehicle and garage
- [ ] Inventory all GLB files and confirm each imports.
- [ ] Verify model scale, orientation, materials, and textures.
- [ ] Show vehicle name, class, and specifications in the catalog.
- [ ] Open a separate 3D preview scene for the selected vehicle.
- [ ] Verify tuning changes actual vehicle parameters.

## Mobile
- [ ] Landscape orientation and full-screen layout.
- [ ] Touch steering, accelerator, brake, and nitro.
- [ ] Gyroscope option and calibration.
- [ ] Camera modes including cockpit.
- [ ] Audio sliders and persistence.
- [ ] Test on the user's physical Android device.

## Release gate
Do not call a milestone complete until automated validation passes and the required manual Android tests are reported.
