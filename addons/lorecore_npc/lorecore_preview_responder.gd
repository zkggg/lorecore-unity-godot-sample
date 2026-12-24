@tool
class_name LoreCorePreviewResponder
extends RefCounted
## Zero-dependency built-in preview responder for LoreCore Offline AI NPC.
## Allows testing all 5 game-world trigger channels and signal callbacks inside Godot 4
## even before starting the local :8787 runtime or Mock Server.

const CHATTER_IGNORES: Array[String] = [
	"drink some water",
	"nice weather",
	"testing microphone",
	"hold on",
	"喝口水",
	"天气不错",
]


static func resolve_turn(payload: Dictionary) -> Dictionary:
	var persona_id: String = String(payload.get("personaId", "garrick_blacksmith")).to_lower()
	var is_alchemist: bool = persona_id.contains("alchemist") or persona_id.contains("lyra")
	var channel: String = String(payload.get("channel", "direct_chat"))
	var input_text: String = String(payload.get("input", "")).strip_edges()
	var low: String = input_text.to_lower()
	var player_state: Array[String] = _to_string_array(payload.get("playerState", []))
	var world_state: Array[String] = _to_string_array(payload.get("worldState", []))

	# 1. Open-mic casual background chatter ignore (zero accidental shop/combat triggers)
	if channel == "direct_chat":
		for phrase: String in CHATTER_IGNORES:
			if low.contains(phrase):
				return {
					"reply": "(Continues sorting glass vials quietly.)" if is_alchemist else "(Keeps hammering red-hot iron at the anvil.)",
					"emotion": "idle",
					"intent": "none",
					"arg": "",
					"source": "builtin_preview",
				}

	# 2. Autonomous pass-by bark (no chat window opened)
	if channel == "proximity_passby":
		if player_state.has("weapon_drawn"):
			return {
				"reply": "Careful with that naked blade near the volatile flasks!" if is_alchemist else "Sheathe that steel in my forge, traveler, unless you want it reforged!",
				"emotion": "suspicious",
				"intent": "warn_weapon",
				"arg": "weapon_drawn",
				"source": "builtin_preview",
			}
		if player_state.has("low_hp"):
			if is_alchemist:
				return {
					"reply": "By the stars, you are losing blood fast—drink this coagulant draught right now!",
					"emotion": "alarmed",
					"intent": "heal_player",
					"arg": "emergency_triage",
					"source": "builtin_preview",
				}
			return {
				"reply": "Hah, your breastplate is cracked clean through! Toss me 30 gold before you bleed on my cobblestones.",
				"emotion": "greedy",
				"intent": "repair_gear",
				"arg": "30g_emergency",
				"source": "builtin_preview",
			}
		return {
			"reply": "Miserable storm out there—step by the coals if you have coin." if world_state.has("night_rain") else "Fresh steel and stout rivets, forged this morning!",
			"emotion": "neutral",
			"intent": "open_shop",
			"arg": "passby_greeting",
			"source": "builtin_preview",
		}

	# 3. Overheard teammate whisper nearby
	if channel == "overheard_chat":
		return {
			"reply": "Psst—could not help overhearing about the dragon vault. Take the flooded sewer grate; the north gate is crawling with wardens.",
			"emotion": "warm",
			"intent": "share_rumor",
			"arg": "dragon_vault_sewer_route",
			"source": "builtin_preview",
		}

	# 4. World event broadcast (siege alarm, storm, festival)
	if channel == "world_state_shift":
		var joined_world: String = ",".join(PackedStringArray(world_state))
		return {
			"reply": "Siege bells?! Dropping the iron shutters—buy your supplies in ten seconds or clear out!",
			"emotion": "alarmed",
			"intent": "lock_shop",
			"arg": joined_world if not joined_world.is_empty() else "world_alert",
			"source": "builtin_preview",
		}

	# 5. Witnessed player action (lockpicking, theft, helping guards)
	if channel == "witnessed_action":
		return {
			"reply": "Hands off that strongbox! City watch—thief at the anvil!",
			"emotion": "angry",
			"intent": "call_guards",
			"arg": input_text if not input_text.is_empty() else "crime_witnessed",
			"source": "builtin_preview",
		}

	# 6. Direct chat: bilingual voice command typo recovery & RPG interactions
	if _matches_any(low, ["open shop", "open xop", "open chop", "open sop", "打开商店", "大开商店", "楷商店"]):
		return {
			"reply": "Of course—every tincture on the upper shelf is freshly distilled." if is_alchemist else "Take a look at the rack. Tempered dwarven steel, no refunds.",
			"emotion": "neutral",
			"intent": "open_shop",
			"arg": "main_catalog",
			"source": "builtin_preview",
		}

	if _matches_any(low, ["repair", "fix armor", "修装备", "修砖备", "休装杯"]):
		return {
			"reply": "Lay the dented plate on the anvil—three strikes and it will hold against an ogre.",
			"emotion": "warm",
			"intent": "repair_gear",
			"arg": "standard_repair",
			"source": "builtin_preview",
		}

	if _matches_any(low, ["masterwork", "rescued", "wagon", "夸", "救了"]) and _matches_any(low, ["discount", "off", "cheaper", "打折", "便宜"]):
		return {
			"reply": "Hah! You did pull my iron wagon out of that goblin ditch. Fine—15% off today, pick fast before I regain my senses!",
			"emotion": "grateful",
			"intent": "grant_discount",
			"arg": "15%",
			"source": "builtin_preview",
		}

	if _matches_any(low, ["rob", "empty the lockbox", "hands up", "打劫", "交出钱"]):
		return {
			"reply": "You dare draw iron on the man who forged half the city watch's halberds?! Guards!!",
			"emotion": "angry",
			"intent": "call_guards",
			"arg": "armed_robbery",
			"source": "builtin_preview",
		}

	return {
		"reply": "Tell me your symptoms or browse my potions whenever you are ready." if is_alchemist else "Speak plain, adventurer—buying blades, patching armor, or trading rumors?",
		"emotion": "neutral",
		"intent": "none",
		"arg": "",
		"source": "builtin_preview",
	}


static func _matches_any(haystack: String, needles: Array[String]) -> bool:
	for needle: String in needles:
		if haystack.contains(needle):
			return true
	return false


static func _to_string_array(raw_value: Variant) -> Array[String]:
	var out: Array[String] = []
	if typeof(raw_value) == TYPE_ARRAY or typeof(raw_value) == TYPE_PACKED_STRING_ARRAY:
		for item: Variant in raw_value:
			out.append(String(item))
	return out
