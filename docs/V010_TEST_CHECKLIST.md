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

## Garage
- [ ] Garage opens from menu
- [ ] Each available JS module can be selected
- [ ] Unsupported module shows fallback notice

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
- [ ] Frame pacing, memory and thermal behavior checked on target phone
