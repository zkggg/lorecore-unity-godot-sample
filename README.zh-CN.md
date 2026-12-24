# LoreCore — 离线游戏 AI NPC 标准插件与跨引擎示例（Godot 4 Addon / Unity / WebGL）

**[English (README.md)](README.md)** | **简体中文**

为 Godot 4、Unity 与 WebGL 游戏装上 **100% 纯离线、零云端账单、随时对游戏世界做出反应的智能 NPC**——提供从 **10 KB** 超轻量级到 **378 MB** 深度自由对话级的六档模型选择，支持 **5 种游戏场景主动触发**、**稳定的游戏动作与情绪回调**、**中英语音指令容错**，且**全程无需任何 C++ `.dll / .dylib / .so` 或 GDExtension 原生动态库**。

[![LoreCore Godot 4 标准插件与编辑器底部五通道测试台](docs/godot-asset-store-thumb-1280x720.png)](https://zkg699513.itch.io/lorecore-npc-studio)

> **免安装 1280×800 网页双 NPC 实时试玩：**
> 直接在浏览器里同时测试两个性格截然不同的角色（火爆贪财的铁匠 vs. 温和慷慨的皇家药师），实时切换 `10 KB`、`100 KB`、`1 MB`、`10 MB` 四档模型与残血/拔刀状态：
> **[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)**

## 1. Godot 4 官方标准插件快速上手（`addons/lorecore_npc`）

本仓库已内置符合 Godot 4 官方 Asset Library 规范的完整插件目录 [`addons/lorecore_npc`](addons/lorecore_npc)，**无需提前启动任何外部服务即可开箱即测**：

1. **安装插件**：在 Godot 4 编辑器顶部 **AssetLib** 搜索安装 **LoreCore Offline AI NPC**（或将 `addons/lorecore_npc` 复制到项目的 `res://addons/lorecore_npc`）。
2. **启用插件**：打开 **项目 -> 项目设置 -> 插件（Project Settings -> Plugins）**，勾选启用 **LoreCore Offline AI NPC**。
3. **编辑器底部一键联调**：点击编辑器底部的 **LoreCore NPC** 面板，即可一键点击测试全部 5 种游戏触发场景（当面砍价、语音错字、残血路过、拔剑警告、旁听密谋、攻城落锁、撬锁抓包）——插件自带零配置离线预览响应，不启动外部进程也能直接在编辑器里跑通全部信号！
4. **挂载节点（`Ctrl+A`）**：在任意场景中按 `Ctrl+A` 搜索添加 **`LoreCoreNpc`** 节点，或直接打开 `res://addons/lorecore_npc/examples/blacksmith_demo.tscn` 按 **F6** 运行：

```gdscript
@onready var npc: LoreCoreNpc = $LoreCoreNpc

func _ready() -> void:
	npc.intent_triggered.connect(func(intent: String, arg: String) -> void:
		print("触发动作: ", intent, " -> ", arg)
	)
	npc.speak_to_npc("open xop right now") # 语音错字秒级识别 -> "open_shop"
	npc.trigger_passby_bark(PackedStringArray(["low_hp"]), PackedStringArray(["night_rain"]))
```

*（说明：遵循 Godot 官方插件库打包规范，仓库的 `.gitattributes` 让 GitHub ZIP 下载包仅干净地解压出 `addons/lorecore_npc/`，绝不污染 Godot 项目根目录。如需同时获取 Unity C# 示例与 Node.js 本地联调服务，请使用 `git clone https://github.com/zkggg/lorecore-unity-godot-sample.git`。）*

## 2. Unity C# 6 行接入示例（零原生 DLL）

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

## 3. 可选本地 HTTP 联调服务（零依赖 Mock 回声脚本）

想在启动商业模型包之前先测试 `127.0.0.1:8787/v1/npc/turn` 本地 HTTP 联调链路？直接运行仓库自带的零依赖 Node.js 18+ 脚本即可（无需 `npm install`）：

```bash
# 1. 一键跑完 8 组游戏触发场景与回调格式自检（耗时小于 120 毫秒）：
node MockServer/lorecore-mock-echo.mjs --self-test

# 2. 在本地 127.0.0.1:8787/v1/npc/turn 启动联调服务：
node MockServer/lorecore-mock-echo.mjs
```

后续换成 itch.io 正式版离线运行时与模型包，**Godot 4 与 Unity 里的调用代码一行都不用改**。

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
- **零动态库跨全平台发版**：纯原生 GDScript 与 C# 脚本，Windows、macOS、Linux、主机、手机与 WebGL 直接打包，告别跨平台插件签名报错。

## 六档体积自由搭配（`10 KB` → `378 MB`）

| 模型名称 | 体积大小 | 适合放在哪类角色上 |
| :--- | :--- | :--- |
| `LoreSpark-10K` | `10.2 KB` | 超轻量 WebGL 网页游戏、同屏成百上千的背景路人村民 |
| `LorePulse-100K` | `96.9 KB` | 能听出玩家客气或挑衅语气、顺着话题回应的常规商人守卫 |
| `LoreWeave-1M` | `1.00 MB` | 能同时处理玩家复合诉求（如套近乎+砍价）与旁听传闻的角色 |
| `LoreSoul-10M` | `9.60 MB` | 受 `[脾气, 贪婪, 信任度]` 滑杆实时驱动、带神态动作描写的特色 NPC |
| `LoreBrain-0.6B` | `50–378 MB` (Pro) | 支持完全自由长对话的重要剧情角色与核心同伴 |
| `LoreTitan-1.7B` | 工作室专属定制 | 按你游戏自己的世界观设定、阵营关系与专属动作指令量身定制 |

## 仓库文件一览

- [`addons/lorecore_npc/`](addons/lorecore_npc) — Godot 4 官方 Asset Library 标准插件（`plugin.cfg`、`LoreCoreNpc` 自定义节点、编辑器底部五通道测试台、`blacksmith_demo.tscn` 示例场景及插件内置 `README.md` / `LICENSE`）
- [`README.md`](README.md) — English Quickstart Guide
- [`MockServer/lorecore-mock-echo.mjs`](MockServer/lorecore-mock-echo.mjs) — 零依赖本地 `/v1/npc/turn` 联调回声脚本与 8 项自动化测试
- [`Unity/BlacksmithShopTrigger.cs`](Unity/BlacksmithShopTrigger.cs) — Unity C# 可直接运行示例
- [`Godot4/blacksmith_shop_trigger.gd`](Godot4/blacksmith_shop_trigger.gd) — Godot 4 单文件极简调用脚本
- [`Protocol/lore_npc_stimulus.schema.json`](Protocol/lore_npc_stimulus.schema.json) — 请求与返回 JSON 字段说明
- [`LICENSE`](LICENSE) — 标准 MIT 开源协议

## 在线试玩与正式版 SDK 获取

- **网页直接试玩双 NPC 沙盒 & 下载完整商业版 SDK**：[https://zkg699513.itch.io/lorecore-npc-studio](https://zkg699513.itch.io/lorecore-npc-studio)
- **版本更新日志**：[https://zkg699513.itch.io/lorecore-npc-studio/devlog](https://zkg699513.itch.io/lorecore-npc-studio/devlog)
