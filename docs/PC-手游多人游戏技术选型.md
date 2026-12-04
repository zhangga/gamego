# 用 OhMyGame 和 Godot 做跨端回合制派对游戏

评估日期为 2026 年 11 月 19 日。目标玩法是小房间回合制或派对对战。以下按个人或小团队开发、Windows 和手机玩家安装原生客户端并能加入同一局来评估。

**建议采用。首个原型做四人分轮对战，允许两人开局。** 玩家在同一轮里各自秘密选择，随后一起看结果。鼠标和触屏都只需点选，对局主要同步选择、阶段和分数，制作精力可以优先花在规则、反馈和玩家之间的互动上。四人和下文的轮数都是原型参数。

## 工具能覆盖什么

- **OhMyGame** 与其 Godot 插件仍处于 Beta。插件能调用本机引擎，支持 `Run in Godot` 和无界面运行，游戏面板的预览则使用 Web 构建。做原生游戏可以在 General 项目启用 Godot 插件、关闭网页预览。建议把能够独立运行和导出的 Godot 工程保存在 Git 中。模型费用取决于接入的服务商或订阅。[官方介绍与费用说明](https://www.ohmygame.ai/about/) · [Godot 插件说明](https://github.com/WhiteTowerAI/ohmygame/blob/v0.0.0-beta.5.8/docs/plugins.md#preinstalled-engine-workflows)
- **OhMyGame 托管房间**面向浏览器游戏，使用 Colyseus 与 WebSocket。其托管的自定义回合制规则由一名玩家的浏览器执行，主机可见完整局面。对暗选、投票、手牌等玩法，建议原生版让独立房间服务器保管秘密选择，只把每个座位有权看到的信息发给它。[官方多人接入文档](https://github.com/WhiteTowerAI/ohmygame/blob/v0.0.0-beta.5.8/docs/multiplayer.md#rules-on-a-players-browser)
- **Godot 原生导出**覆盖 Windows、Android 和 iOS。可从 4.7.2 稳定版和 GDScript 起步，客户端与服务器使用同一引擎版本。Android 需要 JDK、Android SDK 和联网权限 `INTERNET`。iOS 导出需要装有 Xcode 的 macOS，若计划首发就支持 iPhone，应把 Mac 构建和 iPhone 真机加入首轮验证。[4.7.2 稳定版](https://godotengine.org/download/archive/4.7.2-stable/) · [Windows 导出](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html) · [Android 导出](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) · [iOS 导出](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) · [Android 联网权限](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html#initializing-the-network)

## 对局服务如何选择

**同房回合制、暗选、投票或出牌。** 建议用 GDScript 写规则，在一台公网 Linux 服务器以 Godot 无界面模式运行。Windows 和手机通过 WebSocket（公网用 WSS）连接。服务端管理房间码、座位、每轮截止时间、每位玩家的选择和得分。客户端发送本轮的选择，收到结算后在本地播放动画。两端都用 Godot 时可以采用 `WebSocketMultiplayerPeer`。已有 Go 或 TypeScript 后端也可与 Godot 的 `WebSocketPeer` 约定消息格式。[Godot WebSocket](https://docs.godotengine.org/en/stable/tutorials/networking/websocket.html) · [WebSocket 高层联机接口](https://docs.godotengine.org/en/stable/classes/class_websocketmultiplayerpeer.html) · [Godot 专用服务器](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html)

**持续跑位、推挤、抢球的动作派对。** 此时延迟会直接改变碰撞和得分。先做两名玩家争同一个球的测试场景，验证公网延迟下的输入反馈、位置校正，以及手机玩家操作是否吃亏。Godot 的 ENet/UDP 配合无界面权威服务器是这一类原生玩法可测试的路线。[Godot 高层联机](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html) · [传输方式与适用场景](https://docs.godotengine.org/en/stable/tutorials/networking/websocket.html)

## 用一局抢宝验证玩法和技术

1. **先做一屏五轮。** 每轮展示三个不同分值的宝箱。玩家各自暗选一个，独选得分，撞选都落空，超时跳过。全员提交或时间到时由服务器揭晓。找朋友试玩，观察他们是否开始猜对手下一轮怎么选，结算后是否主动再开一局。
2. **把规则写成 AI 能验证的例子。** 给 AI 三个用例，例如独选 3 分箱加 3 分、两人撞箱都得 0 分、同一玩家重发同一选择只算一次。让 AI 实现规则、生成测试、跑无界面回归，再制作按钮、宝箱草图和揭晓动效。人工决定手感、节奏和屏幕上的文字是否清楚。
3. **做一次真正的跨端对局。** Windows 用宽带，Android 真机用蜂窝网络，通过房间码打一局。手机提交后切后台或换网，再回到原座位，检查本轮选择、倒计时和最终分数。揭晓前，其他玩家的客户端只应收到已提交状态。OhMyGame 自带的网页多人自动试玩在本机回环运行，原生试玩与弱网表现要用目标设备验证。[网页试玩范围](https://github.com/WhiteTowerAI/ohmygame/blob/v0.0.0-beta.5.8/docs/multiplayer.md#local-playtests) · [Agent 运行时支持](https://github.com/WhiteTowerAI/ohmygame/blob/v0.0.0-beta.5.8/docs/runtime.md#agent-game-use)
4. **用原型估成本。** 开几间同时结算的满员房，记录服务器 CPU、内存和出网流量，结合机器实际价格估算每房间小时成本。模型订阅或生成调用按开发期记录。当前评估依据官方资料，项目的真机表现和并发容量有待这轮试玩和测量。
