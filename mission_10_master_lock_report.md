# 第 10 关正式主稿锁定报告

## 对象

- 主稿：
  `ming_tactics_godot/assets/maps/mission_10/mission_10_fullbase_master_v1.png`
- 运行底图：
  `ming_tactics_godot/assets/maps/mission_10/mission_10_fullbase_runtime_v1_704.png`
- 对照图：
  `ming_tactics_godot/assets/maps/mission_10/mission_10_alignment_check_v2.png`
- 来源候选：
  `ming_tactics_godot/assets/maps/mission_10/mission_10_fullbase_candidate_v2_raw.png`

## 锁定结论

第 10 关 `龙湾设伏` 已从 V2 候选图推进到当前正式主稿版本。

本次锁定不是说它已经默认启用，而是把资源链补齐到可验收状态：

- 正式主稿尺寸对齐到 `1408x1152`
- 运行底图导出到 `704x576`
- 对照检查图更新到 V2
- 资源索引和规则测试同步切到 `selected_master_pending_visual_qc`

## 为什么这一版可以先锁

1. 中央水湾已经像“诱敌进去再合口”的口袋，而不是普通开阔水面。
2. 左侧伏兵营、下方芦苇侧腰、右侧水寨退路三块职责清楚。
3. 画面能和第 6 关抢渡、第 12 关大水战拉开身份差异。
4. 继续无止境出候选图的收益开始下降，现在更需要进实机验收。

## 仍然保留的谨慎口径

第 10 关当前保持：

- `enabled = false`
- `redesign_status = selected_master_pending_visual_qc`
- `visual_qc_recommendation = pending_visual_qc`

原因是水湾图细节较密，必须在实机里确认：

- 单位圆点和血条不会被湿岸/芦苇吞掉
- 红旗水寨目标不会被屋顶和栈板细节盖住
- 水面、湿岸、可走窄路的逻辑边界与 terrain spec 一致

## 下一步

1. 将 Mission 10 加入下一轮待验收锁图批次
2. 生成包含第 10 关的新版运行底图总览
3. 静态/实机验收后再决定是否并入默认正式底图批次
