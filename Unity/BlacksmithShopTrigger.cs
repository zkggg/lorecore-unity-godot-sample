using System;
using System.Collections;
using System.Text;
using UnityEngine;
using UnityEngine.Networking;

/// <summary>
/// 6-Line Unity C# Quickstart Sample for LoreCore NPC Studio (Zero C++ DLLs).
/// Works out-of-the-box with `node MockServer/lorecore-mock-echo.mjs` on 127.0.0.1:8787,
/// and upgrades seamlessly to the full LoreCore Pro SDK (https://zkg699513.itch.io/lorecore-npc-studio).
/// </summary>
public class BlacksmithShopTrigger : MonoBehaviour
{
    public LoreCoreMockAgent npc;

    private void Start()
    {
        if (npc == null) npc = gameObject.AddComponent<LoreCoreMockAgent>();

        // Guaranteed 100% deterministic GBNF JSON enum intents ("open_shop", "repair_gear", "grant_discount", "lock_shop")
        npc.OnIntentTriggered += (intent, arg) =>
            Debug.Log($"[LoreCore Intent] {intent}({arg})");

        // 1. Direct free-form compound dialogue (Flatter + Haggle resolved in a single turn)
        npc.SpeakToNpc("Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?");

        // 2. Autonomous Proximity Pass-By Bark (Triggered by OnTriggerEnter when player limps past at 15% HP)
        npc.TriggerPassByBark(new[] { "low_hp" }, new[] { "night_rain" });

        // 3. Overheard Interjection (NPC overhears player whispering to a teammate nearby)
        npc.TriggerOverheard("Keep quiet—we sneak into the northern dragon vault tonight!");
    }
}

#if !LORECORE_PRO_SDK
/// <summary>
/// Minimal HTTP wire stub matching LoreCoreNpcAgent's /v1/npc/turn JSON contract so you can
/// press Play in Unity immediately against `node MockServer/lorecore-mock-echo.mjs`.
/// </summary>
public class LoreCoreMockAgent : MonoBehaviour
{
    public string personaId = "garrick_blacksmith";
    public string endpoint = "http://127.0.0.1:8787/v1/npc/turn";
    public event Action<string, string> OnIntentTriggered;

    [Serializable] private class Req { public string personaId; public string channel; public string input; public string[] playerState; public string[] worldState; }
    [Serializable] private class Res { public string reply; public string emotion; public string intent; public string arg; }

    public void SpeakToNpc(string text) => StartCoroutine(Post(new Req { personaId = personaId, channel = "direct_chat", input = text }));
    public void TriggerPassByBark(string[] pState, string[] wState = null) => StartCoroutine(Post(new Req { personaId = personaId, channel = "proximity_passby", playerState = pState, worldState = wState }));
    public void TriggerOverheard(string whisper) => StartCoroutine(Post(new Req { personaId = personaId, channel = "overheard_chat", input = whisper }));

    private IEnumerator Post(Req payload)
    {
        using var req = new UnityWebRequest(endpoint, "POST");
        req.uploadHandler = new UploadHandlerRaw(Encoding.UTF8.GetBytes(JsonUtility.ToJson(payload)));
        req.downloadHandler = new DownloadHandlerBuffer();
        req.SetRequestHeader("Content-Type", "application/json");
        yield return req.SendWebRequest();
        if (req.result == UnityWebRequest.Result.Success)
        {
            var res = JsonUtility.FromJson<Res>(req.downloadHandler.text);
            Debug.Log($"[{personaId} · {res.emotion}] {res.reply}");
            if (!string.IsNullOrEmpty(res.intent) && res.intent != "none")
                OnIntentTriggered?.Invoke(res.intent, res.arg ?? "");
        }
    }
}
#endif
