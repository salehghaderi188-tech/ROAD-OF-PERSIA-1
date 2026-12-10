# ROAD OF PERSIA 0.10 — Test Checklist

## Launch and menu
- [ ] Import and run in Godot 4.3+
- [ ] Main menu opens centered in landscape
- [ ] Start Race opens the 3D driving scene
- [ ] Menu button / Escape reopens menu

## Driving
- [ ] Yuz module loads, or fallback car appears
- [ ] Accelerate, brake/reverse, steering and nitro work
- [ ] Handbrake changes deceleration
- [ ] Road boundaries collide with car
- [ ] Speed and nitro HUD update

## Garage and showroom
- [ ] Vehicle catalogue shows the available GLB cars in a two-column mobile grid
- [ ] Each card shows only the vehicle name, class and performance specifications
- [ ] Every card thumbnail renders its own 3D vehicle model
- [ ] Showroom opens as a separate page and displays the selected 3D model
- [ ] Dragging the showroom model rotates it; automatic slow rotation continues
- [ ] Paint choices update the preview and selected driving vehicle
- [ ] Power, brakes, handling and top-speed tuning update the selected vehicle
- [ ] Empty catalogue state still provides a working return-to-menu button
- [ ] Previous / next vehicle and select-for-driving actions work
- [ ] Showroom information and tuning controls remain reachable on a landscape phone

## Settings
- [ ] Touch, tilt/gyroscope, steering-wheel and hybrid choices
- [ ] Chase, close chase, hood and cockpit camera views
- [ ] Sensitivity slider changes gyro response
- [ ] Master, Music and SFX sliders change audio buses
- [ ] Clear, cloudy and fog settings update environment
- [ ] Day/night cycle toggle works
- [ ] Settings persist after restart

## Audio and Android
- [ ] Engine tone changes with speed
- [ ] Original ambient score plays
- [ ] Physical Android gyroscope is calibrated
- [ ] Touch layout fits landscape screen
- [ ] Showroom stacks the vehicle preview above specifications and tuning on narrow screens
- [ ] Main-menu and showroom back buttons remain reachable on phone
- [ ] Frame pacing, memory and thermal behavior checked on target phone
