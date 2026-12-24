@tool
@icon("res://addons/lorecore_npc/icons/lorecore_npc_icon.svg")
class_name LoreCoreNpc
extends Node
## Offline reactive AI NPC node for Godot 4 (zero GDExtension binaries).
## Supports 5 game-world trigger modes (direct chat, pass-by barks, overheard whispers,
## world events, witnessed actions) and emits structured dialogue & gameplay action signals.

const PreviewResponder = preload("res://addons/lorecore_npc/lorecore_preview_responder.gd")

## Emitted on every completed NPC turn with full structured fields.
signal turn_completed(reply: String, emotion: String, intent: String, arg: String, raw_response: Dictionary)
## Emitted whenever the NPC speaks or reacts visually.
signal dialogue_received(reply: String, emotion: String)
## Emitted whenever a non-"none" gameplay action is triggered (e.g. "open_shop", "repair_gear", "grant_discount").
signal intent_triggered(intent: String, arg: String)
## Emitted if the HTTP request fails and fallback_to_builtin_preview is disabled.
signal request_failed(error_message: String)

@export_group("NPC Identity & Runtime")
## Character persona identifier routed to the local LoreCore runtime.
@export var persona_id: String = "garrick_blacksmith"
## Local HTTP endpoint (works identically with LoreCore Mock Server and full offline model packs).
@export var endpoint: String = "http://127.0.0.1:8787/v1/npc/turn"
## Request timeout in seconds before falling back or reporting an error.
@export_range(0.5, 30.0, 0.5) var timeout_seconds: float = 4.0

@export_group("Preview & Diagnostics")
## When true, automatically uses the built-in zero-setup preview responder if 127.0.0.1:8787 is not running yet.
@export var fallback_to_builtin_preview: bool = true
## Prints NPC replies and triggered intents to the Godot Output console.
@export var print_replies_to_output: bool = false


## 1. Direct player-to-NPC dialogue or voice input.
func speak_to_npc(
	player_text: String,
	player_state: PackedStringArray = PackedStringArray(),
	world_state: PackedStringArray = PackedStringArray(),
	memory_summary: String = ""
) -> void:
	var payload: Dictionary = {
		"personaId": persona_id,
		"channel": "direct_chat",
		"speaker": "player",
		"input": player_text,
		"playerState": Array(player_state),
		"worldState": Array(world_state),
	}
	if not memory_summary.is_empty():
		payload["memorySummary"] = memory_summary
	send_turn(payload)


## 2. Autonomous pass-by bark when a player enters an Area2D / Area3D without opening a chat window.
func trigger_passby_bark(
	player_state: PackedStringArray = PackedStringArray(),
	world_state: PackedStringArray = PackedStringArray(),
	memory_summary: String = ""
) -> void:
	var payload: Dictionary = {
		"personaId": persona_id,
		"channel": "proximity_passby",
		"playerState": Array(player_state),
		"worldState": Array(world_state),
	}
	if not memory_summary.is_empty():
		payload["memorySummary"] = memory_summary
	send_turn(payload)


## 3. Overheard whisper when the player speaks to a teammate near the NPC.
func trigger_overheard(
	overheard_text: String,
	speaker: String = "player_to_ally",
	player_state: PackedStringArray = PackedStringArray(),
	world_state: PackedStringArray = PackedStringArray()
) -> void:
	send_turn({
		"personaId": persona_id,
		"channel": "overheard_chat",
		"speaker": speaker,
		"input": overheard_text,
		"playerState": Array(player_state),
		"worldState": Array(world_state),
	})


## 4. World-state shift broadcast (siege alarm, storm, boss phase, town festival).
func trigger_world_event(world_state: PackedStringArray, event_note: String = "") -> void:
	var payload: Dictionary = {
		"personaId": persona_id,
		"channel": "world_state_shift",
		"worldState": Array(world_state),
	}
	if not event_note.is_empty():
		payload["input"] = event_note
	send_turn(payload)


## 5. Witnessed player action (lockpicking, drawing a weapon, helping town guards).
func trigger_witnessed_action(
	action_id: String,
	player_state: PackedStringArray = PackedStringArray(),
	world_state: PackedStringArray = PackedStringArray()
) -> void:
	send_turn({
		"personaId": persona_id,
		"channel": "witnessed_action",
		"input": action_id,
		"playerState": Array(player_state),
		"worldState": Array(world_state),
	})


## Optional helper: binds an Area2D body_entered signal to trigger automatic pass-by barks.
func bind_proximity_area_2d(area: Area2D, player_group: String = "player") -> void:
	if area == null:
		return
	area.body_entered.connect(func(body: Node) -> void:
		if body != null and (player_group.is_empty() or body.is_in_group(player_group)):
			trigger_passby_bark()
	)


## Optional helper: binds an Area3D body_entered signal to trigger automatic pass-by barks.
func bind_proximity_area_3d(area: Area3D, player_group: String = "player") -> void:
	if area == null:
		return
	area.body_entered.connect(func(body: Node) -> void:
		if body != null and (player_group.is_empty() or body.is_in_group(player_group)):
			trigger_passby_bark()
	)


## Sends a raw /v1/npc/turn JSON dictionary to the configured local endpoint.
func send_turn(payload: Dictionary) -> void:
	var req_payload: Dictionary = payload.duplicate(true)
	if not req_payload.has("personaId") or String(req_payload["personaId"]).is_empty():
		req_payload["personaId"] = persona_id
	if not req_payload.has("channel") or String(req_payload["channel"]).is_empty():
		req_payload["channel"] = "direct_chat"

	var http := HTTPRequest.new()
	http.timeout = timeout_seconds
	add_child(http)
	http.request_completed.connect(
		func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
			http.queue_free()
			if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
				var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
				if typeof(parsed) == TYPE_DICTIONARY:
					var data: Dictionary = parsed
					if not data.has("source"):
						data["source"] = "live_endpoint"
					_dispatch_response(data)
					return
			if fallback_to_builtin_preview:
				var preview_data: Dictionary = PreviewResponder.resolve_turn(req_payload)
				_dispatch_response(preview_data)
			else:
				var err_msg: String = "LoreCore HTTP request failed (result=%d, status=%d) at %s" % [result, response_code, endpoint]
				request_failed.emit(err_msg)
	)
	var err: Error = http.request(
		endpoint,
		PackedStringArray(["Content-Type: application/json"]),
		HTTPClient.METHOD_POST,
		JSON.stringify(req_payload)
	)
	if err != OK:
		http.queue_free()
		if fallback_to_builtin_preview:
			_dispatch_response(PreviewResponder.resolve_turn(req_payload))
		else:
			request_failed.emit("LoreCore HTTPRequest could not start (error=%d)" % err)


func _dispatch_response(data: Dictionary) -> void:
	var reply: String = String(data.get("reply", ""))
	var emotion: String = String(data.get("emotion", "neutral"))
	var intent: String = String(data.get("intent", "none"))
	var arg: String = String(data.get("arg", ""))

	if print_replies_to_output:
		var source_tag: String = "Preview" if String(data.get("source", "")) == "builtin_preview" else "Live"
		print("[LoreCoreNpc:%s | %s · %s] %s" % [source_tag, persona_id, emotion, reply])
		if not intent.is_empty() and intent != "none":
			print("[LoreCoreNpc Intent] %s(%s)" % [intent, arg])

	dialogue_received.emit(reply, emotion)
	if not intent.is_empty() and intent != "none":
		intent_triggered.emit(intent, arg)
	turn_completed.emit(reply, emotion, intent, arg, data)
