extends Node3D
## Drop-in 5-Line Godot 4.x GDScript Caller Sample for LoreCore NPC Studio (Zero GDExtension Binaries)
## Live Interactive Dual-NPC Sandbox & Full SDK: https://zkg699513.itch.io/lorecore-npc-studio

@onready var npc: Node = $LoreCoreNpcAgent

func _ready() -> void:
	npc.on_intent_triggered.connect(func(intent: String, arg: String):
		print("[LoreCore Intent] ", intent, "(", arg, ")")
	)
	npc.say("open xop right now")               # <0.1ms zero-VRAM phonetic ASR recovery -> "open_shop"
	npc.trigger_passby_bark(["weapon_drawn"])   # Guard autonomously warns armed passerby!
