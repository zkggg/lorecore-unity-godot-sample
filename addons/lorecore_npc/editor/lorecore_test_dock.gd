@tool
extends PanelContainer
## In-editor 5-channel NPC test bench dock for LoreCore Offline AI NPC.
## Lets developers test direct chat, voice typo tolerance, pass-by barks, overheard whispers,
## world events, and witnessed actions right inside the Godot 4 Editor bottom panel.

const LoreCoreNpcScript = preload("res://addons/lorecore_npc/lorecore_npc.gd")
const SANDBOX_URL: String = "https://zkg699513.itch.io/lorecore-npc-studio"

var _npc: Node
var _persona_select: OptionButton
var _endpoint_edit: LineEdit
var _input_edit: LineEdit
var _status_label: Label
var _reply_label: RichTextLabel
var _signal_label: Label


func _ready() -> void:
	custom_minimum_size = Vector2(0, 210)
	_npc = LoreCoreNpcScript.new()
	_npc.name = "DockPreviewNpc"
	add_child(_npc)
	_npc.turn_completed.connect(_on_turn_completed)
	_npc.request_failed.connect(_on_request_failed)
	_build_ui()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	# Row 1: Persona selector + Endpoint + Status + Web Sandbox button
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	root.add_child(top_bar)

	var persona_lbl := Label.new()
	persona_lbl.text = "NPC Persona:"
	top_bar.add_child(persona_lbl)

	_persona_select = OptionButton.new()
	_persona_select.add_item("garrick_blacksmith (Fiery Greedy Blacksmith)")
	_persona_select.set_item_metadata(0, "garrick_blacksmith")
	_persona_select.add_item("lyra_alchemist (Calm Royal Alchemist)")
	_persona_select.set_item_metadata(1, "lyra_alchemist")
	_persona_select.item_selected.connect(func(idx: int) -> void:
		_npc.set("persona_id", String(_persona_select.get_item_metadata(idx)))
	)
	top_bar.add_child(_persona_select)

	var ep_lbl := Label.new()
	ep_lbl.text = "Endpoint:"
	top_bar.add_child(ep_lbl)

	_endpoint_edit = LineEdit.new()
	_endpoint_edit.text = "http://127.0.0.1:8787/v1/npc/turn"
	_endpoint_edit.custom_minimum_size = Vector2(230, 0)
	_endpoint_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_endpoint_edit.text_changed.connect(func(new_text: String) -> void:
		_npc.set("endpoint", new_text.strip_edges())
	)
	top_bar.add_child(_endpoint_edit)

	_status_label = Label.new()
	_status_label.text = "Ready (Auto-Fallback On)"
	top_bar.add_child(_status_label)

	var sandbox_btn := Button.new()
	sandbox_btn.text = "Web Sandbox & Offline Models (10 KB - 378 MB)"
	sandbox_btn.pressed.connect(func() -> void:
		OS.shell_open(SANDBOX_URL)
	)
	top_bar.add_child(sandbox_btn)

	# Row 2: 1-Click 5-Channel Gameplay Scenario Triggers
	var presets_bar := HFlowContainer.new()
	presets_bar.add_theme_constant_override("h_separation", 6)
	presets_bar.add_theme_constant_override("v_separation", 4)
	root.add_child(presets_bar)

	_add_preset_btn(presets_bar, "1. Direct: Flatter + Haggle", func() -> void:
		_sync_npc_config()
		_npc.call("speak_to_npc", "Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?")
	)
	_add_preset_btn(presets_bar, "2. Voice Typo: \"open xop\"", func() -> void:
		_sync_npc_config()
		_npc.call("speak_to_npc", "open xop right now")
	)
	_add_preset_btn(presets_bar, "3. Pass-By: 15% HP Bleeding", func() -> void:
		_sync_npc_config()
		_npc.call("trigger_passby_bark", PackedStringArray(["low_hp"]), PackedStringArray(["night_rain"]))
	)
	_add_preset_btn(presets_bar, "4. Pass-By: Weapon Drawn", func() -> void:
		_sync_npc_config()
		_npc.call("trigger_passby_bark", PackedStringArray(["weapon_drawn"]))
	)
	_add_preset_btn(presets_bar, "5. Overheard: Dragon Vault", func() -> void:
		_sync_npc_config()
		_npc.call("trigger_overheard", "Keep quiet—we sneak into the northern dragon vault tonight!")
	)
	_add_preset_btn(presets_bar, "6. World: Siege Alarm", func() -> void:
		_sync_npc_config()
		_npc.call("trigger_world_event", PackedStringArray(["siege_alarm", "night_rain"]))
	)
	_add_preset_btn(presets_bar, "7. Witness: Lockpicking", func() -> void:
		_sync_npc_config()
		_npc.call("trigger_witnessed_action", "lockpick_strongbox")
	)

	# Row 3: Free-form input
	var input_bar := HBoxContainer.new()
	input_bar.add_theme_constant_override("separation", 6)
	root.add_child(input_bar)

	_input_edit = LineEdit.new()
	_input_edit.placeholder_text = "Type any player line or voice typo (e.g. 'open xop', 'repair armor', 'Hands up, empty the lockbox!')..."
	_input_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_input_edit.text_submitted.connect(func(submitted: String) -> void:
		if not submitted.strip_edges().is_empty():
			_sync_npc_config()
			_npc.call("speak_to_npc", submitted.strip_edges())
	)
	input_bar.add_child(_input_edit)

	var send_btn := Button.new()
	send_btn.text = "Send Direct Chat"
	send_btn.pressed.connect(func() -> void:
		var msg: String = _input_edit.text.strip_edges()
		if msg.is_empty():
			msg = "open xop right now"
			_input_edit.text = msg
		_sync_npc_config()
		_npc.call("speak_to_npc", msg)
	)
	input_bar.add_child(send_btn)

	# Row 4: Live response & signal inspector
	_reply_label = RichTextLabel.new()
	_reply_label.bbcode_enabled = true
	_reply_label.fit_content = true
	_reply_label.scroll_active = false
	_reply_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_reply_label.text = "[b]Click any of the 5-channel gameplay triggers above[/b] to test structured NPC dialogue, emotion states, and [code]intent_triggered(intent, arg)[/code] callbacks."
	root.add_child(_reply_label)

	_signal_label = Label.new()
	_signal_label.text = "Node Type: Add 'LoreCoreNpc' in any Scene (Ctrl+A) -> connect intent_triggered(intent, arg)"
	root.add_child(_signal_label)


func _add_preset_btn(parent: Control, label_text: String, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = label_text
	btn.pressed.connect(callback)
	parent.add_child(btn)


func _sync_npc_config() -> void:
	var idx: int = _persona_select.selected
	if idx >= 0:
		_npc.set("persona_id", String(_persona_select.get_item_metadata(idx)))
	_npc.set("endpoint", _endpoint_edit.text.strip_edges())
	_status_label.text = "Sending..."


func _on_turn_completed(reply: String, emotion: String, intent: String, arg: String, raw: Dictionary) -> void:
	var source: String = String(raw.get("source", "live_endpoint"))
	var persona: String = String(_npc.get("persona_id"))
	if source == "builtin_preview":
		_status_label.text = "Built-in Preview (start :8787 for live runtime)"
	else:
		_status_label.text = "Live :8787 Runtime Connected"

	_reply_label.text = "[b][%s · emotion=%s][/b] %s" % [persona, emotion, reply]
	if intent == "none" or intent.is_empty():
		_signal_label.text = "Signals emitted -> dialogue_received(reply, \"%s\") | intent: none (no false action triggered)" % emotion
	else:
		_signal_label.text = "Signals emitted -> intent_triggered(\"%s\", \"%s\") | emotion: \"%s\"" % [intent, arg, emotion]


func _on_request_failed(error_message: String) -> void:
	_status_label.text = "Request Error"
	_signal_label.text = error_message
