# LoreCore — 6-Line Offline AI NPC Sample for Unity, Godot 4 & WebGL

**English** | **[简体中文 (README.zh-CN.md)](README.zh-CN.md)**

Give your Unity, Godot 4, or WebGL game **100% offline, in-character reactive NPCs** across every size budget (**10.2 KB** to **378 MB**)—with **100% GBNF JSON schema lock**, **5 autonomous game-world stimulus channels**, **sub-0.1 ms zero-VRAM bilingual phonetic voice routing**, and **zero native C++ `.dll / .dylib / .so` plugins**.

[![Play Live 1280x800 Dual-NPC Sandbox on itch.io](docs/lorecore-dual-npc-arena.png)](https://zkg699513.itch.io/lorecore-npc-studio)

> **Live 1280×800 Dual-NPC Browser Demo (Zero Install):**
> Test two contrasting NPCs side-by-side (a fiery greedy blacksmith vs. a calm generous royal alchemist) across `10.2 KB`, `96.9 KB`, `1.00 MB`, and `9.60 MB` brains right in your browser:
> **[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)**

## Try It Locally in 30 Seconds (Zero-Dependency Mock Echo Test)

Want to verify how Unity `UnityWebRequest` or Godot 4 `HTTPRequest` receives deterministic NPC intent callbacks **before** buying any neural model pack? Run our zero-dependency Mock Echo Server (requires only Node.js 18+, zero `npm install`):

```bash
# 1. Run 8 automated 5-channel & GBNF JSON schema assertions (< 120 ms):
node MockServer/lorecore-mock-echo.mjs --self-test

# 2. Start the live local Mock Sidecar on 127.0.0.1:8787/v1/npc/turn,
#    then press Play in Unity or F6 in Godot 4 with the sample scripts in this repo!
node MockServer/lorecore-mock-echo.mjs
```

*(Note: `lorecore-mock-echo.mjs` uses deterministic rule echoes for engine wiring verification and contains 0 neural weights. When you switch to the full LoreCore Sidecar or `10.2 KB – 378 MB` neural packs, your Unity/Godot caller code needs **zero changes**.)*

## Why Game Developers Switch to Domain-Pruned Micro-Brains

1. **Beyond 1-on-1 Chat Boxes (`LoreNpcStimulus` 5-Channel Protocol)**: Real game NPCs should not stand mute waiting for a chat prompt. Trigger autonomous reactions from `OnTriggerEnter` pass-bys (`proximity_passby` when the player limps by at 15% HP or with a drawn blade), nearby teammate whispers (`overheard_chat`), siege/storm phase shifts (`world_state_shift`), and stealth lockpicking (`witnessed_action`).
2. **Zero Immersion-Breaking Chatbot Lectures**: Validated across a **20,000-utterance RPG stress benchmark**—pruning 83.8% of non-game vocabulary bloat eliminates out-of-character refusals during fictional RPG combat, robbery, or guard bribery while physically omitting real-world storefront red-line tokens from the vocabulary table.
3. **100% Deterministic JSON & Zero C++ DLLs**: Outputs strictly conform to [`Protocol/lore_npc_stimulus.schema.json`](Protocol/lore_npc_stimulus.schema.json)—never crashing Unity `JsonUtility` or Godot `JSON.parse_string`, and shipping across Windows, macOS, Linux, mobile, and WebGL without native binary code-signing headaches.

## 1. Unity C# Quickstart (Zero Native DLLs)

See full runnable script (with built-in Mock connector): [`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs)

```csharp
npc.OnIntentTriggered += (intent, arg) => Debug.Log($"[LoreCore Intent] {intent}({arg})");

// 1. Free-form compound player chat (Flatter + Haggle resolved in 1 turn)
npc.SpeakToNpc("Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?");

// 2. Autonomous Pass-By Bark (No chat box needed—triggered when bleeding in the rain!)
npc.TriggerPassByBark(new[] { "low_hp" }, new[] { "night_rain" });

// 3. Overheard Interjection (NPC overhears player whispering to a teammate nearby)
npc.TriggerOverheard("Keep quiet—we sneak into the northern dragon vault tonight!");
```

## 2. Godot 4.x GDScript Quickstart (Zero GDExtension)

See full runnable script: [`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd)

```gdscript
intent_triggered.connect(func(intent: String, arg: String): print("Action: ", intent, " -> ", arg))
speak_to_npc("open xop right now")          # <0.1ms phonetic ASR recovery -> "open_shop"
trigger_passby_bark(["weapon_drawn"])       # Guard autonomously warns armed passerby!
```

## 3. Progressive 6-Model Architecture (`10.2 KB` → `378 MB`)

| Named Model | Footprint | Delivery | Primary Use Case |
| :--- | :--- | :--- | :--- |
| `LoreSpark-10K` | `10.2 KB` Int8 | 0 ms Inline | Ultra-light WebGL & background crowd barks |
| `LorePulse-100K` | `96.9 KB` Int8 | 0 ms Default | Intent + player tone + dynamic topic echo |
| `LoreWeave-1M` | `1.00 MB` Int8 | Dynamic Stream | Compound dual-intent turns & overheard sensors |
| `LoreSoul-10M` | `9.60 MB` Int8 | Dynamic Stream | `[Temper, Greed, Trust]` persona & gesture composer |
| `LoreBrain-0.6B` | `50–378 MB` GGUF | Local Sidecar / Pro | Full free-form zero-think generative RPG dialogue |
| `LoreTitan-1.7B` | Custom Studio | Bespoke Distillation | Deep multi-faction studio lore & quest memory |

## Repository Contents

- [`README.zh-CN.md`](README.zh-CN.md) — 简体中文完整接入文档与架构说明
- [`MockServer/lorecore-mock-echo.mjs`](MockServer/lorecore-mock-echo.mjs) — Zero-dependency local `/v1/npc/turn` Mock Echo server & 8-case contract self-test
- [`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs) — Runnable Unity C# caller & Mock wire stub
- [`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd) — Runnable Godot 4 GDScript caller
- [`Protocol/lore_npc_stimulus.schema.json`](Protocol/lore_npc_stimulus.schema.json) — 5-channel `LoreTurnRequest` & GBNF `LoreTurnResponse` JSON schema
- [`LICENSE`](LICENSE) — MIT License for all sample integration scripts & protocol schemas in this repository

## Live Sandbox & Full Commercial SDK

- **Playable Browser Demo & SDK Download**: [https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)
- **v1.1 Technical Launch Devlog & 20k Pruning Benchmark**: [Read on itch.io](https://zkg699513.itch.io/lorecore-npc-studio/devlog/1902914/lorecore-v11-launch-5-autonomous-npc-trigger-modes-6-named-brains-10kb378mb-20k-game-slim-benchmark)
