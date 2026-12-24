# LoreCore — 6-Line Offline Reactive AI NPC Sample (Unity / Godot 4 / WebGL)

**English** | **[简体中文 (README.zh-CN.md)](README.zh-CN.md)**

Add **100% offline, in-character reactive NPCs** to your Unity, Godot 4, or WebGL game—scaling from **10 KB** for lightweight crowd NPCs up to **378 MB** for deep free-form RPG characters, with **5 game-world reaction modes**, **reliable structured action callbacks**, **instant bilingual voice command support**, and **zero native C++ `.dll / .dylib / .so` plugins**.

[![Play Live 1280x800 Dual-NPC Sandbox on itch.io](docs/lorecore-dual-npc-arena.png)](https://zkg699513.itch.io/lorecore-npc-studio)

> **Playable 1280×800 Dual-NPC Browser Sandbox (No Install Required):**
> Walk past, whisper near, or haggle with two contrasting NPCs side-by-side (a fiery greedy blacksmith vs. a calm generous royal alchemist) across `10 KB`, `100 KB`, `1 MB`, and `10 MB` tiers right in your browser:
> **[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)**

## Test Engine Callbacks Locally in 30 Seconds (Zero-Dependency Mock Server)

Want to verify how your Unity or Godot 4 project receives NPC dialogue, emotions, and gameplay action callbacks **before** purchasing a model pack? Run the included zero-dependency Mock Echo Server (Node.js 18+, no `npm install` needed):

```bash
# 1. Run 8 automated gameplay trigger & callback checks (< 120 ms):
node MockServer/lorecore-mock-echo.mjs --self-test

# 2. Start the local Mock endpoint on 127.0.0.1:8787/v1/npc/turn,
#    then press Play in Unity or F6 in Godot 4!
node MockServer/lorecore-mock-echo.mjs
```

*(Note: `lorecore-mock-echo.mjs` returns fixed sample replies so you can test your game's event wiring for free. When you switch to the full LoreCore runtime from itch.io, your Unity/Godot caller code needs **zero changes**.)*

## What LoreCore Lets Your NPCs Do

- **React to the Game World—Not Just a Chat Box (5 Trigger Modes)**:
  - **Direct Chat**: Free-form haggling, bartering, bribery, apologies, threats, and quest rumors.
  - **Pass-By Barks**: When a player limps past at `15% HP` or walks by with a `Weapon Drawn` without opening a chat window, NPCs speak up automatically based on their personality.
  - **Overheard Whispers**: NPCs overhear the player talking to a teammate nearby and chime in naturally.
  - **World Events**: Broadcast siege alarms, midnight storms, or town festivals—merchants bolt their shutters or announce festive deals automatically.
  - **Witnessed Actions**: NPCs react on the spot when they catch the player lockpicking, drawing a weapon, or helping town guards.
- **Stay 100% In-Character & Stream-Safe**: Dark-fantasy robbery, sword-drawing, and guard bribery trigger authentic in-world reactions—never immersion-breaking chatbot lectures—while keeping output clean for Twitch, YouTube, and Steam livestreams.
- **Drive Game Systems Reliably**: Every response returns clean structured fields (`reply`, `emotion`, `intent`, `arg`) ready to open shops, repair armor, grant discounts, or alert guards without breaking your UI parser.
- **Understand Accents & Voice Typos (< 0.1 ms, 0 VRAM)**: Recognizes noisy speech-to-text inputs in English and Chinese (such as `"open xop" -> "open_shop"`) while ignoring casual open-mic background chatter.
- **Ship Across Every Platform Without Native DLL Headaches**: Pure C# and GDScript integration works across Windows, macOS, Linux, consoles, mobile, and WebGL.

## 1. Unity C# Quickstart (6 Lines, Zero Native DLLs)

Full runnable script: [`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs)

```csharp
npc.OnIntentTriggered += (intent, arg) => Debug.Log($"[LoreCore Intent] {intent}({arg})");

// 1. Free-form player chat (compliment + ask for a discount in one sentence)
npc.SpeakToNpc("Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?");

// 2. Autonomous pass-by bark (no chat box needed—triggered when player walks by injured in the rain!)
npc.TriggerPassByBark(new[] { "low_hp" }, new[] { "night_rain" });

// 3. Overheard chime-in (NPC overhears player whispering to a teammate nearby)
npc.TriggerOverheard("Keep quiet—we sneak into the northern dragon vault tonight!");
```

## 2. Godot 4.x GDScript Quickstart (Zero GDExtension)

Full runnable script: [`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd)

```gdscript
intent_triggered.connect(func(intent: String, arg: String): print("Action: ", intent, " -> ", arg))
speak_to_npc("open xop right now")          # Instant voice typo recovery -> "open_shop"
trigger_passby_bark(["weapon_drawn"])       # NPC automatically warns armed passerby!
```

## 3. Choose the Right Model Size for Every Character (`10 KB` → `378 MB`)

| Model Name | Package Footprint | Best Used For |
| :--- | :--- | :--- |
| `LoreSpark-10K` | `10.2 KB` | Ultra-light WebGL games & large crowds of background villagers |
| `LorePulse-100K` | `96.9 KB` | Everyday shopkeepers & guards that react to player tone and topics |
| `LoreWeave-1M` | `1.00 MB` | Characters that handle multi-part player requests & overheard rumors |
| `LoreSoul-10M` | `9.60 MB` | Personality-rich NPCs driven by `[Temper, Greed, Trust]` sliders |
| `LoreBrain-0.6B` | `50–378 MB` (Pro) | Major story & RPG characters with full free-form dialogue |
| `LoreTitan-1.7B` | Custom Studio | Tailored exclusively to your game's world lore, factions, and actions |

## Repository Contents

- [`README.zh-CN.md`](README.zh-CN.md) — 简体中文接入指南与功能概览
- [`MockServer/lorecore-mock-echo.mjs`](MockServer/lorecore-mock-echo.mjs) — Zero-dependency local `/v1/npc/turn` Mock server & 8-case callback self-test
- [`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs) — Runnable Unity C# caller & local Mock connector
- [`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd) — Runnable Godot 4 GDScript caller
- [`Protocol/lore_npc_stimulus.schema.json`](Protocol/lore_npc_stimulus.schema.json) — Request & response JSON format specification
- [`LICENSE`](LICENSE) — MIT License for the sample caller scripts in this repository

## Live Demo & Commercial SDK

- **Try in Browser & Download Full SDK**: [https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)
- **Release Notes & Updates**: [https://zkg699513.itch.io/lorecore-npc-studio/devlog](https://zkg699513.itch.io/lorecore-npc-studio/devlog)
