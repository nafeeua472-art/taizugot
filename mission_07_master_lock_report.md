# 第 7 关正式主稿锁定报告

## 对象

- 主稿：
  `ming_tactics_godot/assets/maps/mission_07/mission_07_fullbase_master_v1.png`
- 运行底图：
  `ming_tactics_godot/assets/maps/mission_07/mission_07_fullbase_runtime_v1_704.png`
- 对照图：
  `ming_tactics_godot/assets/maps/mission_07/mission_07_alignment_check_v2.png`

## 锁定结论

第 7 关现已推进到“当前正式底图版本”。

这次锁定采用和第 5、6 关同样的快速收口策略：只要攻城身份已经硬成立，就不再反复磨第二、第三张，而是直接把完整资源链补齐。

## 为什么这次可以先锁

1. 护城河、门道、城墙、门楼都已经同时成立。
2. 门道是唯一主压线，玩法重心没有跑偏。
3. 红旗位于攻城层次内部，不会误认成野外路口。
4. 城墙两侧硬边界明显，后续落 `obstacle` 空间已经够用。
5. 当前更重要的是尽快把“攻城型战场”的样板锁出来，和第 5、6 关一起形成中段三类地图模板。

## 仍然保留的谨慎口径

虽然已经锁成当前正式版本，但第 7 关仍保持：

- `enabled = false`
- `selected_master_pending_visual_qc`

原因不是资源链不完整，而是还需要：

- 实机肉眼验收
- 和第 2、3、5、6 关一起确认默认底图路线

## 接下来真正该做的

1. 进入第 7 关实机可读性验收
2. 开始回头收第 2、3、5、6、7 关的统一实机验收
3. 最后再统一拍板是否直接启用这批正式底图
