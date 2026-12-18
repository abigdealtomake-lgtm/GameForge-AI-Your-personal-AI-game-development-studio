# Make sure to click **releases** for Updates to the AGENT !

# GameForge AI Agent Kit 

A reusable **GitHub Copilot custom agent** for turning natural-language game ideas into real 2D and 3D projects, importing the user's 3D models, creating animations, validating the result, and producing Windows-ready builds where the installed toolchain allows.

## What's included

- `.github/agents/gameforge.agent.md` — the main GameForge custom-agent profile.
- `.github/prompts/new-game.prompt.md` — a reusable new-game request template, including 3D model and animation fields.
- `Install-GameForge.bat` / `Install-GameForge.ps1` — install the agent into your Copilot user profile on Windows.
- `Launch-GameForge.bat` / `GameForge-Launcher.ps1` — a small Windows form that collects a game idea, 3D model files, model roles, and animation requests, then creates a structured Copilot build prompt, saves it, and copies it to the clipboard.

## Install the agent (Windows)

1. Extract this ZIP to a normal folder, such as `Documents\GameForge-AI-Agent-Kit`.
2. Double-click **`Install-GameForge.bat`**.
3. The installer copies `gameforge.agent.md` to `%USERPROFILE%\.copilot\agents\gameforge.agent.md`.
4. Reload VS Code (or close and reopen Copilot Chat). In Copilot Chat, open the agent picker and select **GameForge**.
5. Start a new chat with GameForge and describe the game you want to create.

The package also includes the workspace agent at `.github/agents/gameforge.agent.md`. To use it only in one repository, copy that file into the repository's `.github\agents\` folder instead of installing it globally.

## Create a ready-to-paste game request

1. Double-click **`Launch-GameForge.bat`**.
2. Enter your game idea and choose 2D/3D, engine preference, and scope. Leave fields blank to let GameForge make creative decisions.
3. Optional: click **Add 3D model files...** and pick your models (`.glb`, `.gltf`, `.fbx`, `.obj`, `.dae`, `.usdz`, `.stl`, `.ply`, `.blend`).
4. In **How each model is used**, describe each model's role. For example: `hero.glb` = playable character; `castle.glb` = static building; `arena.glb` = the map.
5. In **Animation requests**, list the animations you want, or leave it blank to get suitable defaults. Pick an animation approach, or keep **Auto**.
6. Click **Generate prompt + copy**.
7. The launcher saves a timestamped `.md` file in `Desktop\GameForge_Requests` and copies the request to your clipboard.
8. Paste it into Copilot Chat with the **GameForge** agent selected.

The launcher does not itself create or run games and does not automate Copilot. It prepares a detailed build request for the Copilot agent to execute inside your coding workspace. The model file paths in the request must be readable from that workspace.

## Import 3D models

When you give GameForge model files, it:

- Checks each file (format, rig, clips, textures, size, bounds).
- Uses the role you describe: playable character, NPC/enemy, static building or prop, map/level, or attachment.
- Imports the model into the chosen engine, then fixes scale, orientation, pivot, materials, and collision.
- Keeps your original file untouched and works on a copy inside the project.
- Reports any file that is missing, corrupt, or unsupported instead of crashing or faking success.

## Create animations

GameForge can animate imported models and original assets. It uses existing clips when the model has them, authors skeletal keyframe clips when the model has a rig, and uses procedural code-driven motion (or a simple generated rig) when the model has no rig. It also builds character state machines (idle, walk, run, jump, attack, hurt, death) and reports which animations were verified.

## How GameForge chooses an engine

GameForge first respects any existing project and explicit engine preference. For a new project it generally prefers Godot 4 for independent 2D and many 3D games. It can choose Unity, Unreal, browser-based HTML5, or a smaller framework when the request or installed toolchain makes that a better fit.

## Windows game delivery

GameForge is instructed to place Windows release output in `dist\Windows\` and, when the available engine and export tools permit, provide:

- A real Windows x64 executable and all required companion files.
- A ZIP containing the complete runnable game folder.
- A separate editable source project.
- A README explaining controls, requirements, launch steps, and rebuilding.

Some engines require their editor, SDKs, export templates, or runtime components. Copilot cannot conjure unavailable build tools; the agent must report missing dependencies instead of pretending an `.exe` was produced. For example, a Godot Windows export typically includes both an `.exe` and its `.pck` data file.

## Recommended workflow

1. Open the folder where you want the game project to live in VS Code.
2. Open Copilot Chat and select **GameForge**.
3. Give it a natural-language request. You can start broad and refine the game after you see the first playable version.
4. Review proposed terminal commands and approve only the actions you understand and want to run.
5. Ask GameForge to test, package, or upgrade the game as you iterate.

## Important notes

- The agent creates original game code and assets where possible. It should not copy proprietary game assets or copyrighted music.
- Only use 3D models you have the right to use. GameForge records the source path and license notes for supplied models.
- A browser game is not a native Windows executable; GameForge should label that accurately.
- A downloadable release ZIP must contain every runtime file required by the game, not just the `.exe`.
- This kit is an agent profile and prompt launcher, not a game engine, game-hosting service, or autonomous remote build server.

## Compatibility

The custom-agent profile follows the Markdown + YAML-frontmatter convention used by GitHub Copilot custom agents. VS Code supports workspace agents under `.github/agents/` and user-level Copilot agents under `%USERPROFILE%\.copilot\agents\`. Other Copilot surfaces may have different profile locations or capability support; consult the documentation for your exact IDE.
