# Fernando Vidal Porto

**Game & Software Developer | Godot 4 · C++ · Python · OpenGL · Automation**

I am an independent developer based in Brazil, and study Systems Analysis and Development (ADS) at UNINTER. My projects cover gameplay programming, 3D asset integration, editor tooling, playtesting and software automation.

## Featured projects — demos and source

| Project | Try it / review it |
| --- | --- |
| **Lior Engine 0.5** — C++20, OpenGL, Lua | [Windows executable demo](https://github.com/Onsav3seven/lior-engine/blob/main/downloads/Lior-0.5-Windows.zip?raw=true) · [Source, tests and architecture](https://github.com/Onsav3seven/lior-engine) · [37-second editor and play-mode video](https://github.com/Onsav3seven/lior-engine/blob/main/media/lior-editor-preview.mp4?raw=true) |
| **Contramão** — Godot arcade racing | [20-second gameplay](https://github.com/Onsav3seven/contramao/blob/main/media/contramao-gameplay.mp4?raw=true) · [Complete Godot snapshot](https://github.com/Onsav3seven/contramao/blob/main/downloads/Contramao-Godot-Source.zip?raw=true) · [Build instructions](https://github.com/Onsav3seven/contramao) |
| **Porto Automation** — Python administrative workflows | [Application and offline automation demo](https://github.com/Onsav3seven/porto-automation) |
| **Vales de Aurora** — Godot RPG prototype | [Runnable standalone weather study](https://github.com/Onsav3seven/vales-de-aurora) |
| **FALSE** — Godot horror prototype | [Controller excerpt and asset credits](https://github.com/Onsav3seven/false) |
| **Roblox projects** — Lua gameplay prototypes | [Live experience links and access notes](https://github.com/Onsav3seven/roblox-projects) |

The Windows Lior bundle includes the executable and sample scene; extract the entire ZIP before running. Contramão's complete source snapshot runs with Godot 4.7.2. Porto Automation includes an offline demonstration using synthetic data, with no external credentials required. Each repository documents its architecture and setup.

**Verification:** Lior compiled with MinGW-w64 and passed its scene-document regression test. Porto Automation passed 104 local tests. Contramão and the Vales weather study passed headless startup checks; this is not a full graphical playthrough. The Lior video shows actual entity editing and in-editor play mode. FALSE remains a source excerpt; Roblox place source files are not distributed.

## Porto Idiomas 1.2 | Android app

I built an English-learning app for Brazilian Portuguese speakers using Java, Android WebView, and JavaScript. It includes offline listening exercises, speech-to-text transcript comparison, spaced review, and optional conversational AI integrations. See the [project overview](porto-idiomas/README.md).

## Game development

### Vales de Aurora

A Godot 4 fantasy RPG prototype with connected regions, class selection, NPC routes and dialogue, interactive props, and combat effects. The source samples show a [weather controller](vales-de-aurora-weather.gd) and a [door interaction](vales-de-aurora-interaction.gd).

![Vales de Aurora gameplay](vales-de-aurora.jpg)

[Aqualumius in-game effects preview](aqualumius.png)

#### Vales de Aurora NPC Pack | Unity

A fantasy character pack for Unity featuring five FBX models: Borgon, Elara, Kenji, Mara, and Thalia. The `.unitypackage` also includes the `ElencoAurora.cs` Unity Editor script.

**Price: US$3.99 for the full pack.**

[Ask about purchasing the NPC pack](mailto:trabalhodesenvolvimetosoft@gmail.com?subject=Vales%20de%20Aurora%20NPC%20Pack%20-%20Purchase%20Inquiry)

### Contramão | Windows and Android

A night-time arcade racing prototype with drift, nitro, reactive cameras, a garage and pursuit systems. To review the Android port, start with the [touch and controller mappings](contramao-android-gameplay.gd#L1419-L1466), then compare how the [Android physics loop](contramao-android-gameplay.gd#L733-L743) and the [Windows physics loop](contramao-gameplay.gd#L598-L608) read steering, drift, and nitro input.

![Contramão gameplay](contramao.png)

### FALSE

A first-person Godot horror prototype focused on exploration, puzzle interactions and enemy encounters. See the [player controller sample](false-player-controller.gd) and the [third-party asset credits](false-asset-credits.md).

### Roblox projects

I built these Roblox Studio prototypes to test gameplay ideas and demonstrate my Lua scripting skills.

- [Robloxscape](https://www.roblox.com/pt/games/132667803842440/Robloxscape)
- [Pula ou Cai](https://www.roblox.com/pt/games/122080100430101/Pula-ou-Cai)

The links open the experience pages on Roblox. Play access may depend on your Roblox account.

## Engine and software projects

### Lior Engine 0.5 | 3D game editor and runtime

I created Lior Engine, a Windows 3D editor and player using C++, OpenGL 3.3 and Lua 5.4. The editor supports scene hierarchy, entity inspection and in-editor playtesting. The sample source below illustrates scene handling and rendering.

- [Scene document source sample](lior-scene_document.cpp)
- [Renderer source sample](lior-renderer.cpp)
### Lior games | Estação Eco and Setor 07

**Estação Eco** is a Windows arena FPS prototype built with Lior Engine 0.5. The player navigates an arena and disables six robots before the shield runs out. Robot patrols and attacks are scripted in Lua. The project demonstrates how a scene authored in the editor runs as a standalone game.

**Setor 07** is a separate playable sample scene built with Lior Engine.

[View the Estação Eco Lua gameplay sample](eco.lua)

### Porto Automation

I created Porto Automation as an independent software project focused on automation. It is part of my software development portfolio alongside game development and engine tooling. I can discuss the project and its workflow in a walkthrough.

## Additional work

### Stylized 3D animation tooling | Three.js / Blender workflow

An in-progress technical production pipeline for original animation. It uses rigged character models, modular materials and reusable motion controls to achieve a hand-drawn 2D look in a 3D environment.

- **Reusable character components:** modular garment meshes, articulated hands, eye sockets and facial expression controls with deterministic restoration of the original rig state.
- **Motion and camera tools:** motion-capture retargeting, contact-aware prop interaction, independently timed background actions and event-driven cinematic camera changes.
- **Validation:** frame-by-frame viewport tests at 24 fps, regression checks on protected poses and rollback tests. A 5-second integrated character preview was tested across 120 frames; additional modules are still being integrated.

This is a development-stage technical demonstration, not a completed animated episode. Private character assets, production files and unreleased footage are not distributed here.


- **3D and animation:** a low-poly rock study, a fantasy world map, modular fantasy character concepts, and short-form animation and video experiments.
- **Independent research:** [Reconstruction of Complex Systems by Path Annihilation Under Maximum Noise Regime](https://philpapers.org/rec/VIDROC-2) and [We Are Information](https://philpapers.org/archive/VIDWAI.pdf).

## About this repository

This repository preserves the original portfolio samples. The featured-project links above lead to separate repositories with the available runnable demonstrations, complete source snapshots or clearly labeled excerpts. Third-party assets retain the terms of their respective licenses.

[LinkedIn](https://www.linkedin.com/in/fernando-vidal-porto-4193271a1/)

