# ROAD OF PERSIA — Release 0.6

## Fixes and changes
- Main menu title and actions are centered with larger typography and wider buttons.
- Start Race explicitly loads `res://scenes/main.tscn` as a PackedScene and displays an actionable error page if loading fails.
- Player creation uses the preloaded player script directly, avoiding dependence on the global script-class cache on a fresh Android import.
- Steering buttons are grouped at the lower-left; brake, gas and nitro are grouped at the lower-right.
- Touch targets are larger and labels more readable.
- Nitro boost now activates visible exhaust flames and a warm glow, while the chase camera widens its field of view.

## Existing gameplay foundation
- Procedural Tehran roadside blocks, lit windows, street signs and Alborz ridge backdrop.
- Three camera modes, speed/nitro HUD, gyro setting, radio demo and menu pages.

## Validation status
The source has been updated and reviewed for expected scene paths and references. It has not been run in the Godot editor or on the user's Android phone in this session. If the device still fails to enter the race scene, the new menu error page should report the load/transition failure; send that screen to diagnose the exact remaining issue.

## Art status
R-01 and the Tehran–Alborz route are still procedural 3D prototype geometry. Production-grade imported car models, animated Persian cheetah cinematic, recorded cheetah roar/engine audio, traffic AI and final environmental textures are not included yet.
