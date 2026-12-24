# LoreCore Offline AI NPC — Godot 4 Plugin (`addons/lorecore_npc`)

Add **100% offline, in-character reactive NPCs** to your Godot 4 game with **5 game-world reaction modes**, **structured emotion and gameplay action signals**, **bilingual English/Chinese voice typo recovery**, and **zero GDExtension native binaries** (exports cleanly to Windows, macOS, Linux, mobile, consoles, and Web).

- **Playable 1280×800 Dual-NPC Browser Sandbox & Full Offline Models (`10 KB` → `378 MB`)**:
  [https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)
- **Source Repository & Optional Node.js Mock Server**:
  [https://github.com/zkggg/lorecore-unity-godot-sample](https://github.com/zkggg/lorecore-unity-godot-sample)

## 1. Enable & Test in 10 Seconds Inside Godot 4

1. Copy `addons/lorecore_npc` into your project's `res://addons/lorecore_npc` (or install directly from Godot's **AssetLib** tab).
2. Open **Project -> Project Settings -> Plugins** and enable **LoreCore Offline AI NPC**.
3. Click **LoreCore NPC** in Godot's bottom panel to test all **5 gameplay trigger modes** (`Direct Chat`, `Pass-By Bark`, `Overheard Whisper`, `World Event`, `Witnessed Action`) immediately—even without an external server running, thanks to the built-in offline preview responder!
4. Or open `res://addons/lorecore_npc/examples/blacksmith_demo.tscn` and press **F6** (`Run Current Scene`).

## 2. Add `LoreCoreNpc` to Any NPC Scene (4 Lines of GDScript)

Press **Ctrl+A** (`Add Child Node`), search for **`LoreCoreNpc`**, attach it to your NPC, and connect its signals:

```gdscript
@onready var npc: LoreCoreNpc = $LoreCoreNpc

func _ready() -> void:
	npc.intent_triggered.connect(func(intent: String, arg: String) -> void:
		print("Action: ", intent, " -> ", arg) # e.g. open_shop, repair_gear, grant_discount(15%)
	)
	npc.speak_to_npc("open xop right now") # Voice typo recovery -> "open_shop"
	npc.trigger_passby_bark(PackedStringArray(["low_hp"]), PackedStringArray(["night_rain"]))
```

### Automatic Proximity Pass-By Helper (`Area2D` / `Area3D`)

```gdscript
npc.bind_proximity_area_2d($DetectArea2D, "player")
# Or in 3D:
npc.bind_proximity_area_3d($DetectArea3D, "player")
```

## 3. Switching From Built-In Preview to Full Offline AI Models

Your GDScript code and node signals require **zero changes** when moving from prototype to production:

- **Built-in Zero-Setup Preview**: Works immediately inside Godot (`fallback_to_builtin_preview = true`).
- **Local HTTP Runtime (`127.0.0.1:8787/v1/npc/turn`)**: Drop in the full offline LoreCore Runtime (`LoreSpark-10K` `10.2 KB` crowd NPCs up to `LoreBrain-0.6B` `50–378 MB` free-form RPG characters) from [https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio).

## License

This Godot 4 integration plugin and its example files are released under the [MIT License](LICENSE).
