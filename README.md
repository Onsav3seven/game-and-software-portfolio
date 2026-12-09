# Fernando Vidal Porto | Game & Software Development

I am an independent developer based in Brazil, and study Systems Analysis and Development (ADS) at UNINTER. My projects cover gameplay programming, 3D asset integration, editor tooling, playtesting and software automation.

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

- **3D and animation:** a low-poly rock study, a fantasy world map, modular fantasy character concepts, and short-form animation and video experiments.
- **Independent research:** [Reconstruction of Complex Systems by Path Annihilation Under Maximum Noise Regime](https://philpapers.org/rec/VIDROC-2) and [We Are Information](https://philpapers.org/archive/VIDWAI.pdf).

## About this repository

The source files are portfolio samples from larger local projects. They reference scenes, headers or assets in their respective development projects and are provided for review. The Roblox prototypes are linked above. The Godot and Lior projects are represented here by screenshots and source samples. Third-party assets retain the terms of their respective licenses.

[LinkedIn](https://www.linkedin.com/in/fernando-vidal-porto-4193271a1/)

