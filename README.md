# Godot Solar System Demo

Godot Solar System is a cinematic procedural solar system demo built in Godot with Fennara MCP.

The project shows a shader-driven Earth scene that grew into a full visual solar system with the Sun, Mercury, Venus, Mars, Jupiter, Saturn, Uranus, and Neptune. It focuses on visual polish, procedural planet materials, atmospheric glow, free camera movement, and the Fennara feedback loop for checking scenes, runtime errors, and screenshots while the project was being built.

## Video

[![Watch the Godot Solar System demo](https://img.youtube.com/vi/-sZWC-wh1K0/maxresdefault.jpg)](https://youtu.be/-sZWC-wh1K0)

Watch the demo:

https://youtu.be/-sZWC-wh1K0

## What It Shows

- A Godot 4 solar system visualization scene
- Procedural shader planets with distinct visual styles
- A detailed Earth with terrain, oceans, mountains, atmosphere, and day/night lighting
- Sun glow and stylized planet materials for rocky, cloudy, and gas giant worlds
- A procedural sky shader instead of star nodes or a starfield mesh
- Free camera controls for flying around the scene
- Fennara-assisted Godot workflow: build, run, inspect errors, validate scenes, capture screenshots, and iterate

## Controls

- `WASD`: Move
- `Q` / `E`: Move down / up
- `Mouse`: Look around
- `Mouse wheel`: Move forward / backward
- `Shift`: Fast movement
- `Esc`: Release mouse
- Click the viewport to capture mouse again

## Project Structure

```text
scenes/
  SolarSystemScaleDemo.tscn
  RaymarchedPlanetDemo.tscn
  Earth.tscn
  Sun.tscn
  Mercury.tscn
  Venus.tscn
  Mars.tscn
  Jupiter.tscn
  Saturn.tscn
  Uranus.tscn
  Neptune.tscn

scripts/
  SolarSystemSimulation.gd
  SolarSystemFreeCamera.gd
  PlanetOrbitCamera.gd
  PlanetDebugOverlay.gd

shaders/
  planet_visual.gdshader
  planet_atmosphere.gdshader
  procedural_space_sky.gdshader
  solar_system_space_sky.gdshader
  sun_visual.gdshader
  sun_halo.gdshader
  mercury_visual.gdshader
  venus_visual.gdshader
  mars_visual.gdshader
  gas_giant_visual.gdshader
```

## Requirements

- Godot 4.6 or newer
- Forward Plus renderer recommended

Open the project in Godot and run the main scene:

```text
res://scenes/RaymarchedPlanetDemo.tscn
```

The project also includes the full solar system scene:

```text
res://scenes/SolarSystemScaleDemo.tscn
```

## Notes

This is a demo project, not a production simulation. The goal is to show how Fennara can help an AI agent build, inspect, validate, and fix a real Godot project with engine feedback.

Fennara:
https://www.fennara.io

Godot MCP with Fennara:
https://www.fennara.io/godot-mcp
