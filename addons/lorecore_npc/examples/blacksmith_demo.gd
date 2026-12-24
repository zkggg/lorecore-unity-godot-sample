extends Node
## Runnable Godot 4 demo script using the LoreCoreNpc addon node.
## Open `res://addons/lorecore_npc/examples/blacksmith_demo.tscn` and press F6!

@onready var npc: LoreCoreNpc = $LoreCoreNpc


func _ready() -> void:
	npc.print_replies_to_output = true
	npc.intent_triggered.connect(_on_npc_intent)

	# 1. Direct free-form chat: compliment + ask for a discount in one sentence
	npc.speak_to_npc("Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?")

	# 2. Voice command typo recovery ("open xop" -> "open_shop")
	npc.speak_to_npc("open xop right now")

	# 3. Autonomous pass-by bark when an injured player walks past in the rain
	npc.trigger_passby_bark(PackedStringArray(["low_hp"]), PackedStringArray(["night_rain"]))

	# 4. Overheard teammate whisper nearby
	npc.trigger_overheard("Keep quiet—we sneak into the northern dragon vault tonight!")


func _on_npc_intent(intent: String, arg: String) -> void:
	print("[Game System Hook] Executing gameplay action -> ", intent, "(", arg, ")")
