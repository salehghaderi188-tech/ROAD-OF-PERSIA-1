# ROAD OF PERSIA — Release 0.7

## Menu and progression
- Main menu now includes Start Race, Story Mode, 3D Garage, World Map, Radio, Settings and Exit Game.
- Settings exposes gyro steering, sensitivity, graphics preset, Driver's Guide and World Map shortcuts.
- Exit Game uses a confirmation dialog.
- Season 01 map exposes Tehran, Karaj and Damavand test entries; Chalus, Caspian Coast and Central Desert are shown as future locked regions.

## Garage and vehicle selection
- Garage renders the selected vehicle in a live 3D SubViewport showroom with floor, key/fill lighting and camera.
- Selection persists in the local road_of_persia.cfg settings file.
- Race car reads the selected R-Series slot and applies a matching paint and basic performance tuning preset.
- R-01 uses a lofted custom mesh body with glass canopy, lights, wheels, aero parts and nitro flames.

## Driving world
- Procedural asphalt shader and lane/edge markings.
- Expanded terrain, boulders, Alborz ridges, roadside pine trees, reflectors, lamp posts and Tehran-style blocks.
- Four moving ambient traffic vehicles.
- Three camera views, mobile touch clusters and nitro boost remain available.
- Graphics preset changes ambient lighting and shadow enablement.

## Audio
- Procedural engine-rev loop responds to speed and throttle.
- Original low-volume synthesized score plays in the race scene.
- Radio menu continues to offer three generated demo stations.
- These are synthesized prototypes, not recorded engine, animal or licensed music assets.

## Validation and production status
- Source files and scene paths were inspected in GitHub.
- Godot CLI/editor is not installed in this build environment, so no project import, parser, runtime or Android device test could be executed here.
- The environment and vehicle remain procedural 3D prototypes, not photorealistic production PBR assets. The animated cheetah intro, recorded roar, recorded engine layers, unique separate map routes and full open world remain future milestones.
