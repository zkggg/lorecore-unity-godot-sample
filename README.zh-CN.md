# LoreCore — 6 行代码接入离线游戏 AI NPC 示例（Unity / Godot 4 / WebGL）

**[English (README.md)](README.md)** | **简体中文**

为 Unity、Godot 4 与 WebGL 游戏提供 **100% 纯离线、绝不跳戏出戏的反应式 NPC 大脑矩阵**（体积覆盖 **10.2 KB** 微核至 **378 MB** 生成式 GGUF）——内置 **100% GBNF 语法状态机锁死 JSON 输出**、**5 通道游戏世界感知触发**、**小于 0.1 ms 零显存中英同音字语音纠错**，且 **零原生 C++ `.dll / .dylib / .so` 动态库依赖**。

[![在 itch.io 浏览器内直接试玩 1280x800 双 NPC 同屏沙盒](docs/lorecore-dual-npc-arena.png)](https://zkg699513.itch.io/lorecore-npc-studio)

> **免安装 1280×800 网页端双 NPC 实时沙盒：**
> 直接在浏览器里同屏对比两个性格截然相反的商人（火爆贪财的矮人铁匠 vs. 温和慷慨的皇家炼金术士），自由切换 `10.2 KB`、`96.9 KB`、`1.00 MB`、`9.60 MB` 四档模型与残血/拔刀状态：
> **[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)**

## 30 秒本地白盒试跑（零依赖 Mock 回声测试脚本）

在购买正式模型包之前，想先在自己的 Unity 或 Godot 4 工程里验证事件回调能不能跑通？本仓库附带了**零第三方依赖**的离线回声测试脚本（仅需本机装有 Node.js 18+，无需 `npm install`）：

```bash
# 1. 一键运行 8 组五通道刺激、同音字语音纠错与 JSON Schema 自动化自检（耗时小于 120 ms）：
node MockServer/lorecore-mock-echo.mjs --self-test

# 2. 在本地 127.0.0.1:8787/v1/npc/turn 启动 Mock Sidecar 服务，
#    随后直接在 Unity 点 Play 或在 Godot 4 按 F6 即可收到实时意图回调！
node MockServer/lorecore-mock-echo.mjs
```

*（说明：`lorecore-mock-echo.mjs` 仅使用固定规则模拟接口回声，用于在买前零成本验证引擎状态机联调，不包含任何神经网络模型权重。后续替换为 itch.io 正式版 LoreCore Sidecar 或 `10.2 KB – 378 MB` 模型包时，**游戏端调用代码一行都不用改**。）*

## 为什么专门针对游戏场景重做微模型与词表裁剪？

把通用聊天小模型直接塞进商业独立游戏里，通常会撞上三堵墙：

1. **告别“不点聊天框就罚站”的木头人（5 通道 `LoreNpcStimulus` 感知协议）**：真实游戏里的 NPC 不该只等玩家打字。除了当面对话（`direct_chat`），还原生支持玩家残血或拔刀经过碰撞体时**主动搭话喊话**（`proximity_passby`）、听到玩家与队友密谋时**旁听插嘴**（`overheard_chat`）、攻城警钟或暴雨降临时**自动关店防御**（`world_state_shift`），以及**目睹玩家撬锁偷窃当场抓现行**（`witnessed_action`）。
2. **砍掉 83.8% 无关词表与“AI 客服爹味说教”**：经 **20,000 条 RPG 极端语料压测**——砍掉游戏用不到的多语种生僻字、现实股票百科与通用聊天机器人的道德说教模板后，玩家在奇幻剧情里扮演“拔刀打劫”或“塞金币贿赂守卫”时，NPC 会 100% 按角色性格愤怒叫卫兵或贪婪收钱（**0% 跳戏说教**）；同时在词表底层物理剔除现实平台违禁词 Token（占 **0 字节**权重），主播直播不踩雷。
3. **100% 合法 JSON 与零 C++ DLL 跨平台发版**：输出严格对齐 [`Protocol/lore_npc_stimulus.schema.json`](Protocol/lore_npc_stimulus.schema.json)，绝不会因为多吐一句解释把 Unity `JsonUtility` 或 Godot `JSON.parse_string` 干崩；客户端为纯原生 C# / GDScript 脚本，跨 Windows、macOS、Linux、移动端与 WebGL 免去动态库签名噩梦。

## 1. Unity C# 快速接入示例（零原生 DLL）

完整可运行脚本（已内建 Mock 联调桩，拖进空物体即可点 Play）：[`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs)

```csharp
npc.OnIntentTriggered += (intent, arg) => Debug.Log($"[LoreCore Intent] {intent}({arg})");

// 1. 自由复合对话：一句话同时包含“夸手艺套近乎 + 救过商队求打八五折”
npc.SpeakToNpc("Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?");

// 2. 碰撞体路过自主搭话：无需打开聊天框，玩家 15% 残血淋雨路过铁匠铺时自动触发！
npc.TriggerPassByBark(new[] { "low_hp" }, new[] { "night_rain" });

// 3. 旁听插嘴：NPC 听到玩家在旁边和队友悄悄商量夜袭北门龙库
npc.TriggerOverheard("Keep quiet—we sneak into the northern dragon vault tonight!");
```

## 2. Godot 4.x GDScript 快速接入示例（零 GDExtension）

完整可运行脚本：[`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd)

```gdscript
intent_triggered.connect(func(intent: String, arg: String): print("触发动作: ", intent, " -> ", arg))
speak_to_npc("open xop right now")          # 小于 0.1ms 零显存语音同音纠错 -> "open_shop"
trigger_passby_bark(["weapon_drawn"])       # 玩家拔剑路过，守卫/商人自动出声警告！
```

## 3. 六档具名模型体积阶梯（`10.2 KB` → `378 MB`）

| 模型代号 | 体积占用 | 加载方式 | 适用游戏场景 |
| :--- | :--- | :--- | :--- |
| `LoreSpark-10K` | `10.2 KB` Int8 | 0 ms 内联瞬启 | 超轻量 WebGL 小游戏、同屏百人背景村民路过喊话 |
| `LorePulse-100K` | `96.9 KB` Int8 | 0 ms 默认常驻 | 意图路由 + 玩家语气情绪感知 + 话题关键词回声 |
| `LoreWeave-1M` | `1.00 MB` Int8 | 按需流式加载 | 单句拆解“套近乎+砍价”等复合双意图、旁听传感器 |
| `LoreSoul-10M` | `9.60 MB` Int8 | 按需流式加载 | 基于 `[脾气, 贪婪, 信任度]` 三维性格与动作神态动态合成台词 |
| `LoreBrain-0.6B` | `50–378 MB` GGUF | 本地 Sidecar / Pro 包 | 无思索延迟微调生成式 RPG 大核，支持完全自由长对话 |
| `LoreTitan-1.7B` | 工作室定制蒸馏 | 按世界观专属裁剪 | 多阵营长线记忆、大型复杂世界观设定集专属定制 |

## 仓库目录结构

- [`README.md`](README.md) — English Quickstart & Architecture Guide
- [`MockServer/lorecore-mock-echo.mjs`](MockServer/lorecore-mock-echo.mjs) — 零依赖本地 `/v1/npc/turn` Mock 回声服务与 8 项协议自检脚本
- [`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs) — Unity C# 可直接运行示例与 Mock 联调客户端
- [`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd) — Godot 4 GDScript 可直接运行示例
- [`Protocol/lore_npc_stimulus.schema.json`](Protocol/lore_npc_stimulus.schema.json) — 五通道请求 `LoreTurnRequest` 与响应 `LoreTurnResponse` JSON Schema
- [`LICENSE`](LICENSE) — 本仓库内示例脚本与协议 Schema 均采用 MIT 开源协议

## 在线试玩与完整商业授权 SDK

- **在线双 NPC 网页试玩 & 完整 SDK 下载**：[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)
- **v1.1 首发技术日志 & 20,000 条词表裁剪实测报告**：[前往 itch.io 阅读](https://zkg699513.itch.io/lorecore-npc-studio/devlog/1902914/lorecore-v11-launch-5-autonomous-npc-trigger-modes-6-named-brains-10kb378mb-20k-game-slim-benchmark)
