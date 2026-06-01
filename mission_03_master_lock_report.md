# 第 3 关正式主稿锁定报告

## 对象

- 主稿：
  `ming_tactics_godot/assets/maps/mission_03/mission_03_fullbase_master_v1.png`
- 运行底图：
  `ming_tactics_godot/assets/maps/mission_03/mission_03_fullbase_runtime_v2_704.png`
- 对照图：
  `ming_tactics_godot/assets/maps/mission_03/mission_03_alignment_check_v3.png`

## 锁定结论

第 3 关现已从“第一顺位候选图”推进到“当前正式底图版本”。

这次锁定不是重新推翻方向，而是基于已经验证正确的 `candidate_v2`，把资源链补齐到和第 2 关同一档：

- 正式主稿尺寸对齐到 `1408x1152`
- 运行底图导出到 `704x576`
- 对照检查图版本同步更新
- 资源索引与测试一并切换

## 为什么这次可以先锁

1. 整军校场身份已经成立
2. 中线、两翼、河滩三件事都已经能稳定读出来
3. terrain spec 和 alignment 流程已经同步
4. 当前更需要把样板方法复制到后续关卡，而不是继续无限等待“完美下一张”

## 仍然保留的谨慎口径

虽然已经锁成当前正式版本，但第 3 关仍保持：

- `enabled = false`
- `selected_master_pending_visual_qc`

原因不是资源链不完整，而是还需要：

- 实机肉眼验收
- 和第 2 关一起确认默认底图路线

## 接下来真正该做的

1. 进入第 3 关实机可读性验收
2. 把第 1-3 关的方法扩到第 5、6、7 关
3. 最后再统一拍板是否直接启用第 2、3 关正式底图
