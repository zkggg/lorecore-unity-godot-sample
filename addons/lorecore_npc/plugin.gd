@tool
extends EditorPlugin
## Registers the LoreCoreNpc custom node type and the in-editor "LoreCore NPC" bottom test panel.

const CUSTOM_NODE_NAME: String = "LoreCoreNpc"
const NPC_SCRIPT = preload("res://addons/lorecore_npc/lorecore_npc.gd")
const NPC_ICON = preload("res://addons/lorecore_npc/icons/lorecore_npc_icon.svg")
const DOCK_SCRIPT = preload("res://addons/lorecore_npc/editor/lorecore_test_dock.gd")

var _test_dock: Control


func _enter_tree() -> void:
	add_custom_type(CUSTOM_NODE_NAME, "Node", NPC_SCRIPT, NPC_ICON)
	_test_dock = DOCK_SCRIPT.new()
	add_control_to_bottom_panel(_test_dock, "LoreCore NPC")


func _exit_tree() -> void:
	remove_custom_type(CUSTOM_NODE_NAME)
	if is_instance_valid(_test_dock):
		remove_control_from_bottom_panel(_test_dock)
		_test_dock.queue_free()
		_test_dock = null
