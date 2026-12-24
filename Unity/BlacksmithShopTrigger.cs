using UnityEngine;
using LoreCore;

/// <summary>
/// Drop-in 6-Line Unity C# Caller Sample for LoreCore NPC Studio (Zero C++ DLLs)
/// Live Interactive Dual-NPC Sandbox & Full SDK: https://zkg699513.itch.io/lorecore-npc-studio
/// </summary>
public class BlacksmithShopTrigger : MonoBehaviour
{
    public LoreCoreNpcAgent npc;

    private async void Start()
    {
        // Guaranteed 100% deterministic GBNF JSON enum intents ("open_shop", "repair_gear", "grant_discount", "lock_shop")
        npc.OnIntentTriggered += (intent, arg) =>
            Debug.Log($"[LoreCore Intent] {intent}({arg})");

        // 1. Direct free-form compound dialogue (Flatter + Haggle resolved in a single turn)
        await npc.Say("Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?");

        // 2. Autonomous Proximity Pass-By Bark (Triggered by OnTriggerEnter when player limps past at 15% HP)
        await npc.TriggerPassByBark(new[] { "low_hp", "night_rain" });

        // 3. Overheard Interjection (NPC overhears player whispering to a teammate nearby)
        await npc.TriggerOverheard("Keep quiet—we sneak into the northern dragon vault tonight!");
    }
}
