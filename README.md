# 雾隐档案：校史馆的十七分钟

> HarmonyOS 校园线索推理与多结局探索 App · 主题一「迷雾档案」
>
> 课程：鸿蒙高级应用开发工程师认证 ｜ 作者：朱殷韦（20230313133）｜ 独立完成

**一句话介绍**：七十周年校庆前夜，校史馆的「启明徽章」在闭馆后的十七分钟里消失。玩家以校史志愿讲解员的身份穿行三个场景，收集六条线索，让选择改变后续事件，并在最终判断中决定真相的走向。

| 首页 | 线索获取 | 线索板 |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01-home.jpg" width="240"> | <img src="docs/screenshots/03-event-clue.jpg" width="240"> | <img src="docs/screenshots/04-clue-board.jpg" width="240"> |

| 最终判断 | 结局 A · 晨雾散去 | 进程重启后恢复 |
| :---: | :---: | :---: |
| <img src="docs/screenshots/05-final-judgment.jpg" width="240"> | <img src="docs/screenshots/06-ending-dawn.jpg" width="240"> | <img src="docs/screenshots/08-restored-home.jpg" width="240"> |

## 功能与规则

- **3 个可探索场景**：校史馆（默认开放）、图书馆旧报刊室（完成 E02 后开放）、旧实验楼摄影社暗房（取得「借阅登记」后开放）。
- **12 个有意义的事件节点**：事件卡区分「可调查 / 未解锁 / 已归档」，锁定事件会说明缺少的前置条件。
- **6 条可查阅线索**：展柜检修单、监控黑屏日志、1987年校报复印、借阅登记、47秒录音、暗房木盒；线索板可查看摘要、详情、来源和类别。
- **选择改变后续**：例如 E03 先与值班员沟通后，E04 会直接出现「打开工具柜检查」并显示不同的正文；若直接调取监控，则需要先在 E04 道歉，事件保持可调查。E09 需要同时具备三条指定线索，E11 在取得 C06 时才会出现「把木盒放到她面前」的分支。
- **5 个阶段**：接受调查 → 现场搜证 → 线索比对 → 最终判断 → 结局；阶段圆点、线索数量和进度条随状态更新。
- **2 个条件结局**：只有集齐六条线索，并提交「苏禾 + 揭露复刻品真相 + 公开全部证据推动复核」才进入「晨雾散去」，否则进入「雾锁钟楼」。
- **存档与恢复**：每次选择、切换场景、完成事件和提交判断后写入 Preferences；结束进程后重新打开，首页展示「继续调查」，可恢复线索、事件、场景、阶段和判断结果。
- **重开**：首页与调查页的「重新调查 / 重开」会先确认，确认后清空当前调查并回到 E01。

## 技术架构

![系统架构图](docs/figures/architecture.png)

- **表现层**：单个 ArkUI 页面组件 `Index.ets`，用 `@State` 持有 `GameState`、场景、当前事件与最终判断选择；使用 `@Builder` 复用事件卡、线索卡、场景卡和选项卡。面板通过条件渲染进入 `Stack`，进度条使用 `.animation()` 更新。
- **规则层**：`GameEngine.ets` 以纯函数完成条件检查、状态复制与迁移、阶段计算、结局判定、存档编解码；`StoryData.ets` 将 3 个场景、12 个事件、6 条线索、2 个结局以及判断选项全部数据化。
- **数据层**：`GameStore.ets` 封装 Preferences 的 `getPreferences / get / put / flush / delete`；存档键为 `investigation_save_v1`，存储名为 `mist_archive_store_v1`。
- **测试**：11 条 Hypium 仪器测试，入口为 `entry_test`。

更详细的需求、数据模型、接口和验收方式见 [软件需求说明书](docs/软件需求说明书.md)。

## 开发环境

| 工具 | 版本/说明 |
| --- | --- |
| 开发工具 | DevEco Studio 5.0.13.230（DevEco Studio 5.0.5 Release） |
| HarmonyOS SDK | API 17（5.0.5 Release） |
| 语言/模型 | ArkTS、Stage 模型 |
| 测试框架 | @ohos/hypium 1.0.21 |
| 运行设备 | HarmonyOS 5.0.5(17) 手机模拟器（1260 × 2720） |
| 工程 | `entry`，Bundle name `com.example.mistarchive` |

## 运行方法

### 在 DevEco Studio 中运行

1. 用 DevEco Studio 打开本仓库目录（需要 API 17 SDK）。
2. 等待 OhPM 依赖同步完成；项目已声明 `@ohos/hypium` 与 `@ohos/hamock`。
3. 启动 HarmonyOS 5.0.5(17) 手机模拟器，选择 `entry` 模块运行。
4. 进入首页后点击「开始调查」；完整流程为：

`开始调查 → 接受委托 → 展柜锁芯 → 安抚值班员并调监控 → 维修间工具柜 → 图书馆搬合订本 → 借阅登记 → 调阅1987特刊 → 暗房照片 → 定时器暗格 → 留言本 → 天台对质 → 时间线复盘 → 最终判断`

### 命令行构建与安装（本机路径示例）

```powershell
$env:DEVECO_SDK_HOME = "C:\Program Files\Huawei\DevEco Studio\sdk"
$env:PATH = "C:\Program Files\Huawei\DevEco Studio\tools\node;" + $env:PATH
cd D:\MistArchive
& "C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" `
  --mode module -p product=default -p buildMode=debug assembleHap --no-daemon

$hdc = "C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe"
& $hdc -t 127.0.0.1:5555 install entry\build\default\outputs\default\entry-default-unsigned.hap
& $hdc -t 127.0.0.1:5555 shell aa start -b com.example.mistarchive -a EntryAbility
```

### 运行自动化测试

```powershell
& "C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" `
  --mode module -p module=entry@ohosTest -p product=default -p buildMode=test assembleHap --no-daemon

& $hdc -t 127.0.0.1:5555 install entry\build\default\outputs\ohosTest\entry-ohosTest-unsigned.hap
& $hdc -t 127.0.0.1:5555 shell "aa test -b com.example.mistarchive -m entry_test -s unittest OpenHarmonyTestRunner -s timeout 60000"
```

本机实测结果：**Tests run: 11, Failure: 0, Error: 0, Pass: 11, Ignore: 0**。

| 测试类别 | 用例 |
| --- | --- |
| 正常 | 完整证据链进入真相结局；补充行动不误归档；E03 选择改变 E04 正文与可选行动 |
| 边界 | 4 条线索可进入判断但得到迷雾结局；6 条线索但错误处置/嫌疑人；非法最终选项；阶段与进度 |
| 异常 | 锁定事件无法执行；无效事件/行动与重复行动失败且状态不变 |
| 存档/数据 | JSON 编解码往返与损坏 JSON；3 场景/12 事件/6 线索/2 结局的数据规模 |

测试记录与现场输出见 [测试说明](docs/test-report.md) 与 [仪器测试原始输出](docs/test-output.txt)。

## 目录说明

```text
MistArchive/
├─ AppScope/                          应用级配置与图标资源
├─ entry/
│  └─ src/
│     ├─ main/
│     │  ├─ ets/
│     │  │  ├─ entryability/          UIAbility 入口
│     │  │  ├─ models/                GameModels.ets
│     │  │  ├─ data/                  StoryData.ets
│     │  │  ├─ engine/                GameEngine.ets
│     │  │  ├─ storage/               GameStore.ets
│     │  │  └─ pages/                 Index.ets
│     │  └─ resources/                字符串、颜色、图标
│     └─ ohosTest/
│        └─ ets/test/                 GameEngine.test.ets 等
├─ docs/
│  ├─ 软件需求说明书.md
│  ├─ test-report.md
│  ├─ test-output.txt
│  ├─ video/                          完整流程运行录屏
│  ├─ figures/                        架构图与业务流程图
│  └─ screenshots/                    真实运行截图
├─ build-profile.json5
├─ oh-package.json5
└─ README.md
```

## 数据与结局判定

存档是单个 JSON 对象，主要字段为 `clues`、`completedEvents`、`usedChoices`、`flags`、`activeScene`、`stage`、`endingId`、`suspectId`、`motiveId`、`actionId`。`decodeState()` 会校验空串、JSON 损坏、案件标识和版本；加载失败时界面提示并清理坏存档，重新开始。

结局规则（`submitJudgment()`）：

```text
dawn ⇔ 线索 C01—C06 全部获得
       ∧ suspect = suhe
       ∧ motive  = expose
       ∧ action  = open
否则 fog
```

## 截图与运行证据

- 调查过程中的线索获取与事件归档：[03-event-clue.jpg](docs/screenshots/03-event-clue.jpg)
- 六条线索的证据完整度视图：[04-clue-board.jpg](docs/screenshots/04-clue-board.jpg)
- 最终判断与证据链完整状态：[05-final-judgment.jpg](docs/screenshots/05-final-judgment.jpg)
- 结局 A「晨雾散去」：[06-ending-dawn.jpg](docs/screenshots/06-ending-dawn.jpg)
- 结局 B「雾锁钟楼」（4/6 条线索的真实分支）：[11-ending-fog.jpg](docs/screenshots/11-ending-fog.jpg)
- E03 直接调监控后，E04 通过道歉补救并继续调查：[12-e04-after-apology.jpg](docs/screenshots/12-e04-after-apology.jpg)
- 进程结束前（线索 6/6、线索比对阶段）：[07-before-restart.jpg](docs/screenshots/07-before-restart.jpg)
- 结束进程并重新启动后的首页恢复入口：[08-restored-home.jpg](docs/screenshots/08-restored-home.jpg)

## 运行演示录屏

完整流程实机录屏（约 5 分 40 秒，无声；从干净首页开始，包含三场景探索、线索获取、时间线复盘、最终判断、结局 A「晨雾散去」及六条线索总览）：

[mistarchive-demo.mp4](docs/video/mistarchive-demo.mp4)

## 开发与提交说明

- 作者：朱殷韦（20230313133，23物联1，信息工程学院物联网工程）
- 本项目为独立完成；如需补充小组信息，可在报告与 README 中另行添加。
- GitHub 账号：[zhuyinwei](https://github.com/zhuyinwei) ｜ 仓库地址：[zhuyinwei/MistArchive](https://github.com/zhuyinwei/MistArchive)
- 截图均在 HarmonyOS 5.0.5(17) 手机模拟器上实际运行取得；测试结果由 `entry_test` 仪器测试输出整理。

## License

仅用于课程学习与答辩展示，剧情、人物与地点均为虚构。
