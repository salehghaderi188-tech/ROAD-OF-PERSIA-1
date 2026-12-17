# ROAD OF PERSIA v0.10 — Android device validation

This checklist is separate from the headless CI smoke test. A successful CI run proves only that the project imported, scripts parsed, selected scene nodes were created, and the debug APK export completed.

## Before installing
- Download the artifact named `road-of-persia-v010-android-debug` from the successful Android workflow run.
- Extract the APK from the downloaded artifact ZIP.
- Install it on an Android ARM64 phone. This is a debug-signed test build, not a Play Store release.
- Allow the phone's package installer to install the test APK if Android asks for permission.

## Device launch
- [ ] App installs without package parsing or signature errors.
- [ ] App launches in landscape orientation and immersive fullscreen.
- [ ] No black screen, frozen splash screen, crash, or immediate return to launcher.
- [ ] Main menu is visible, centered, readable, and touch responsive.
- [ ] Menu music starts and volume settings respond.

## Garage and vehicles
- [ ] Vehicle catalogue shows vehicle name, class and specs without a standalone R badge.
- [ ] All expected available vehicle cards appear; missing model files are clearly reported rather than silently showing blank cards.
- [ ] Selecting a vehicle opens a separate 3D showroom page.
- [ ] The selected 3D model is visible, correctly scaled, grounded, textured and facing the expected direction.
- [ ] Model rotation, paint choices and tuning controls respond.
- [ ] Back navigation returns to catalogue and menu without freezing.

## Driving scene
- [ ] Start Race enters the 3D world and the player vehicle is visible.
- [ ] Gas accelerates; brake slows; holding brake after stopping reverses.
- [ ] Left and right steering respond while moving.
- [ ] Nitro changes acceleration and consumes/refills the nitro meter.
- [ ] Drift/handbrake changes vehicle behavior.
- [ ] Camera modes include chase and cockpit/interior if available.
- [ ] Road collision, lane markings, guardrails and signs are visible.
- [ ] Tehran-to-Karaj route and Alborz switchbacks remain connected; no road gaps or floating props.

## Android-specific checks
- [ ] Touch controls fit the entire landscape display and do not overlap key HUD/menu items.
- [ ] Touch targets are large enough and do not stick after the finger is lifted.
- [ ] Gyroscope mode works on the physical device and can be disabled.
- [ ] Engine sound changes with throttle/speed; music and SFX sliders work.
- [ ] No overheating, severe stutter, memory warning, or repeated crash during a 10-minute drive.
- [ ] Reopen the app and confirm saved settings persist.

## Evidence to send back
Send screenshots of: main menu, vehicle catalogue, 3D showroom, driving HUD, and the most demanding Alborz section. If a crash occurs, include the exact step and any Android error dialog.

## Important limitations
- The CI APK uses a temporary debug keystore and is for device testing only. Do not publish it or use it as a release update.
- The workflow currently targets ARM64 and Android API 33 for this test pipeline.
- A successful APK export does not certify visual quality, device compatibility across all Android models, stable frame rate, or release readiness.
