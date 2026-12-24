# LoreCore — 6 行代码接入离线游戏 AI NPC 示例（Unity / Godot 4 / WebGL）

**[English (README.md)](README.md)** | **简体中文**

为 Unity、Godot 4 与 WebGL 游戏装上 **100% 纯离线、零云端账单、随时对游戏世界做出反应的智能 NPC**——提供从 **10 KB** 超轻量级到 **378 MB** 深度自由对话级的六档模型选择，支持 **5 种游戏场景主动触发**、**稳定的游戏动作与情绪回调**、**中英语音指令容错**，且**全程无需任何 C++ `.dll / .dylib / .so` 原生动态库**。

[![在 itch.io 浏览器内直接试玩 1280x800 双 NPC 同屏沙盒](docs/lorecore-dual-npc-arena.png)](https://zkg699513.itch.io/lorecore-npc-studio)

> **免安装 1280×800 网页双 NPC 实时试玩：**
> 直接在浏览器里同时测试两个性格截然不同的角色（火爆贪财的铁匠 vs. 温和慷慨的皇家药师），实时切换 `10 KB`、`100 KB`、`1 MB`、`10 MB` 四档模型与残血/拔刀状态：
> **[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)**

## 30 秒本地联调体验（零依赖 Mock 回声测试脚本）

买正式包之前，想先在自己的 Unity 或 Godot 4 项目里试一下事件回调怎么接？直接运行仓库自带的零依赖 Mock 脚本即可（仅需 Node.js 18+，无需 `npm install`）：

```bash
# 1. 一键跑完 8 组游戏触发场景与回调格式自检（耗时小于 120 毫秒）：
node MockServer/lorecore-mock-echo.mjs --self-test

# 2. 在本地 127.0.0.1:8787/v1/npc/turn 启动联调服务，
#    随后直接在 Unity 点 Play 或在 Godot 4 按 F6 就能看到控制台实时触发游戏动作！
node MockServer/lorecore-mock-echo.mjs
```

*（说明：`lorecore-mock-echo.mjs` 返回固定测试台词，方便你免费验证游戏端的回调接线；后续换成 itch.io 正式版运行时与模型包，**游戏里的调用代码一行都不用改**。）*

## 它能让你的游戏 NPC 做到什么？

- **不用等玩家点开聊天框——5 种游戏场景主动反应**：
  - **自由当面对话**：讨价还价、以物易物、塞钱贿赂、赔礼道歉、威胁恐吓、打听传闻都能自然接招。
  - **玩家路过主动搭话**：玩家 `15% 残血` 或 `拔着武器` 从旁边经过时，不用开口，贪财铁匠就会吆喝着收 30 金币帮你修破甲，药师则会主动冲出来递止血药。
  - **旁听队友对话插嘴**：玩家在旁边和队友悄悄商量潜入路线，NPC 听见后会按自己的性格与信任度主动搭腔。
  - **世界环境实时联动**：攻城警钟敲响、深夜暴雨或城镇庆典开启时，商人会自动落锁关店或推出庆典折扣。
  - **目击玩家行为反应**：当场看到玩家撬锁、拔刀或救助守卫，立刻触发叫卫兵、警告或涨好感。
- **全程不出戏、主播直播安全**：奇幻剧情里的拔剑冲突、抢劫或贿赂守卫都能 100% 按角色人设回应，绝不会冒出“作为 AI 我不能……”的出戏台词，同时自动规避现实违规风险。
- **稳定驱动游戏逻辑与 UI**：每次回应固定输出 `{ reply, emotion, intent, arg }` 标准字段，直接连到你的商店开关、装备修理、打折改价、切表情动画，绝不乱格式报错。
- **秒懂中英文口音与语音错字（零显存占用、小于 0.1 毫秒）**：玩家开麦被语音识别成“大开商店”、“修砖备”、“open xop”也能准确执行对应动作；平时喝水闲聊零误触。
- **零动态库跨全平台发版**：纯原生 C# 与 GDScript 脚本，Windows、macOS、Linux、主机、手机与 WebGL 直接打包，告别跨平台插件签名报错。

## 1. Unity C# 6 行接入示例（零原生 DLL）

完整可运行脚本：[`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs)

```csharp
npc.OnIntentTriggered += (intent, arg) => Debug.Log($"[LoreCore Intent] {intent}({arg})");

// 1. 自由对话：一句话里同时夸手艺套近乎 + 求打八五折
npc.SpeakToNpc("Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?");

// 2. 路过主动搭话：无需点聊天框，玩家残血淋雨经过铁匠铺时自动触发！
npc.TriggerPassByBark(new[] { "low_hp" }, new[] { "night_rain" });

// 3. 旁听插嘴：NPC 听到玩家在旁边和队友商量夜探龙库
npc.TriggerOverheard("Keep quiet—we sneak into the northern dragon vault tonight!");
```

## 2. Godot 4.x GDScript 接入示例（零 GDExtension）

完整可运行脚本：[`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd)

```gdscript
intent_triggered.connect(func(intent: String, arg: String): print("触发动作: ", intent, " -> ", arg))
speak_to_npc("open xop right now")          # 语音错字秒级识别 -> "open_shop"
trigger_passby_bark(["weapon_drawn"])       # 玩家拔剑路过，NPC 自动出声警告！
```

## 3. 六档体积自由搭配（`10 KB` → `378 MB`）

| 模型名称 | 体积大小 | 适合放在哪类角色上 |
| :--- | :--- | :--- |
| `LoreSpark-10K` | `10.2 KB` | 超轻量 WebGL 网页游戏、同屏成百上千的背景路人村民 |
| `LorePulse-100K` | `96.9 KB` | 能听出玩家客气或挑衅语气、顺着话题回应的常规商人守卫 |
| `LoreWeave-1M` | `1.00 MB` | 能同时处理玩家复合诉求（如套近乎+砍价）与旁听传闻的角色 |
| `LoreSoul-10M` | `9.60 MB` | 受 `[脾气, 贪婪, 信任度]` 滑杆实时驱动、带神态动作描写的特色 NPC |
| `LoreBrain-0.6B` | `50–378 MB` (Pro) | 支持完全自由长对话的重要剧情角色与核心同伴 |
| `LoreTitan-1.7B` | 工作室专属定制 | 按你游戏自己的世界观设定、阵营关系与专属动作指令量身定制 |

## 仓库文件一览

- [`README.md`](README.md) — English Quickstart Guide
- [`MockServer/lorecore-mock-echo.mjs`](MockServer/lorecore-mock-echo.mjs) — 零依赖本地 `/v1/npc/turn` 联调回声脚本与 8 项自动化测试
- [`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs) — Unity C# 可直接运行示例
- [`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd) — Godot 4 GDScript 可直接运行示例
- [`Protocol/lore_npc_stimulus.schema.json`](Protocol/lore_npc_stimulus.schema.json) — 请求与返回 JSON 字段说明
- [`LICENSE`](LICENSE) — 本仓库内示例调用脚本采用 MIT 协议

## 在线试玩与正式版 SDK 获取

- **网页直接试玩双 NPC 沙盒 & 下载完整商业版 SDK**：[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)
- **版本更新日志**：[https://zkg699513.itch.io/lorecore-npc-studio/devlog](https://zkg699513.itch.io/lorecore-npc-studio/devlog)
