# 模块测试说明

## 1. 测试环境与入口

- 设备：HarmonyOS 5.0.5(17) 手机模拟器，127.0.0.1:5555
- 模块：`entry_test`（ohosTest 构建目标），入口 `OpenHarmonyTestRunner`
- 命令：`aa test -b com.example.mistarchive -m entry_test -s unittest OpenHarmonyTestRunner -s timeout 60000`
- 测试代码：`entry/src/ohosTest/ets/test/GameEngine.test.ets`
- 测试套件：`GameEngine`，共 11 条

## 2. 运行结果

```text
[PASS] GameEngine / normal_01_full_chain_reaches_dawn
[PASS] GameEngine / normal_02_non_completing_action_keeps_event_open
[PASS] GameEngine / normal_03_choice_changes_later_event_and_availability
[PASS] GameEngine / boundary_01_four_clues_can_judge_but_fog
[PASS] GameEngine / boundary_02_complete_clues_but_wrong_disposal_is_fog
[PASS] GameEngine / exception_01_locked_event_cannot_resolve_or_mutate
[PASS] GameEngine / exception_02_invalid_ids_and_repeat_choice_fail
[PASS] GameEngine / boundary_03_invalid_final_option_rejected
[PASS] GameEngine / state_01_stage_and_progress_follow_rules
[PASS] GameEngine / save_01_codec_round_trip_and_corruption
[PASS] GameEngine / data_01_story_scale_matches_design
---- Tests run: 11, Failure: 0, Error: 0, Pass: 11, Ignore: 0
```

## 3. 用例设计说明

| 类别 | 用例 | 输入/前置 | 关键断言 |
| --- | --- | --- | --- |
| 正常 | normal_01 | 完整调查路径（E01—E12 全部完成，6 条线索），提交 suhe / expose / open | 6 条线索、可以最终判断、endingId=dawn、stage=4 |
| 正常 | normal_02 | E02 先选「沿着展柜走一圈」 | 事件仍未完成；该行动从可选列表消失；再执行检查锁芯后完成并增加 1 条线索 |
| 正常 | normal_03 | E03 直接调取监控，进入 E04 | 首次 E04 没有「打开工具柜检查」，正文含「抱着胳膊」；道歉后正文含「主动打开工具柜」且行动出现 |
| 边界 | boundary_01 | 4 条线索（缺 C03/C06），未完成 E12 时提交，随后完成 E12 再提交 | 未完成 E12 时拒绝；4 条线索时可以提交但 endingId=fog；stage 2 → 3 → 4 |
| 边界 | boundary_02 | 六条线索但选择 hide 或错误嫌疑人 cheng | 均进入 fog |
| 边界 | boundary_03 | 完成 E12 后提交不存在的嫌疑人 nobody | 返回 ok=false，提示「最终判断的选项不完整或无效」，状态不变 |
| 异常 | exception_01 | 仅 4 条线索时访问 E09 | 事件为 locked；resolveChoice 返回失败且状态字符串未改变 |
| 异常 | exception_02 | 不存在的事件/行动、已完成的 E01 重复选择 | 全部失败；turns 不增加，线索数保持 0 |
| 状态 | state_01 | 依次完成 E01—E06 的指定行动 | stage 按 0→1→2 变化；4 条线索时进度为 67% |
| 存档 | save_01 | 编码 6 线索状态后解码；输入空串与损坏 JSON | 字段往返一致；空串抛出「存档内容为空」；坏 JSON 抛出「存档格式损坏，无法解析」 |
| 数据 | data_01 | 读取静态数据常量 | 3 个场景、12 个事件、6 条线索、2 个结局 |

## 4. 现场持久化验证（非仪器测试）

1. 在模拟器上完成 6 条线索并进入「线索比对」阶段；
2. 使用 `aa force-stop com.example.mistarchive` 结束进程，确认进程列表中不再存在应用进程；
3. 重新执行 `aa start -b com.example.mistarchive -a EntryAbility`；
4. 首页显示「调查进行中」、线索 6/6、旧实验楼、已保存时间；
5. 点击「继续调查」后恢复到保存的场景和阶段。

对应截图：`docs/screenshots/07-before-restart.jpg` 与 `docs/screenshots/08-restored-home.jpg`。

## 4.1 分支路线复核

另从新档开始，按「E03 直接调取监控 → E04 向顾师傅道歉 → 打开工具柜 → 图书馆查看借阅登记 → 暗房取照片 → 天台对话 → E12 时间线复盘」的真实操作路线推进，只取得 C01、C02、C04、C05 四条线索；提交「苏禾 / 揭露复刻品真相 / 公开全部证据」后页面实际进入结局 B「雾锁钟楼」，证据回收显示 4/6。修复后的 E04 分支截图见 `docs/screenshots/12-e04-after-apology.jpg`，结局 B 截图见 `docs/screenshots/11-ending-fog.jpg`。

## 5. 限制与说明

- 仪器测试集中在纯规则引擎和存档编解码，UI 交互通过模拟器实际点击验证；
- 由于没有额外引入 Mock 框架依赖，测试不访问网络、文件或界面，不依赖外部 Mock 服务；
- 错误分支均以 `ChoiceResolution.ok=false` / `FinalResult.ok=false` 表示，不通过抛异常控制业务流。
