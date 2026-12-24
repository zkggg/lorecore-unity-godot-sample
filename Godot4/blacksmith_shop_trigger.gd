extends Node
## Godot 4.x GDScript Quickstart Sample for LoreCore NPC Studio (Zero GDExtension Binaries).
## Run `node MockServer/lorecore-mock-echo.mjs` and press F6 in Godot 4 to see live intent signals!
## Live Interactive Dual-NPC Sandbox & Full SDK: https://zkg699513.itch.io/lorecore-npc-studio

signal intent_triggered(intent: String, arg: String)

@export var persona_id: String = "garrick_blacksmith"
@export var endpoint: String = "http://127.0.0.1:8787/v1/npc/turn"

func _ready() -> void:
	intent_triggered.connect(func(intent: String, arg: String):
		print("[LoreCore Intent] ", intent, "(", arg, ")")
	)
	speak_to_npc("open xop right now")          # <0.1ms phonetic ASR recovery -> "open_shop"
	trigger_passby_bark(["weapon_drawn"])       # Guard autonomously warns armed passerby!

func speak_to_npc(player_text: String) -> void:
	_post_turn({"personaId": persona_id, "channel": "direct_chat", "input": player_text})

func trigger_passby_bark(player_state: Array, world_state: Array = []) -> void:
	_post_turn({"personaId": persona_id, "channel": "proximity_passby", "playerState": player_state, "worldState": world_state})

func _post_turn(payload: Dictionary) -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(_r: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		if code == 200:
			var res = JSON.parse_string(body.get_string_from_utf8())
			if typeof(res) == TYPE_DICTIONARY:
				print("[", persona_id, " · ", res.get("emotion", "idle"), "] ", res.get("reply", ""))
				var intent := String(res.get("intent", "none"))
				if intent != "none":
					intent_triggered.emit(intent, String(res.get("arg", "")))
		http.queue_free()
	)
	http.request(endpoint, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(payload))
