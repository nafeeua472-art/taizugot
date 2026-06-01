# 第 3 关逻辑同步报告

## 目标

把第 3 关从“新版主稿方向已经对了，但运行里还挂着旧 V1 图和旧地形层”，推进到：

- 新版候选图
- 新版运行底图
- 新版对照图
- 新版 terrain spec

四者说同一种话。

## 本轮结果

### 已切换的资源

- 主稿候选：
  `ming_tactics_godot/assets/maps/mission_03/mission_03_fullbase_candidate_v2_master.png`

- 运行底图：
  `ming_tactics_godot/assets/maps/mission_03/mission_03_fullbase_runtime_v1_704.png`

- 对照图：
  `ming_tactics_godot/assets/maps/mission_03/mission_03_alignment_check_v2.png`

### 已切换的索引

`ming_tactics_godot/data/art/mission_map_layers.json`

现在第 3 关不再指向旧：

- `mission_03_full_ai_v1.png`
- `mission_03_full_ai_v1_704.png`
- `mission_03_alignment_check_v1.png`

而是正式指向新版候选主稿链路。

## 地形层重做结论

新版第 3 关不再是“树林 + 两块路面”的旧思路，而是：

1. 中线校场主道 -> `road`
2. 左翼射练区 -> `road`
3. 右翼障碍训练区 -> `road`
4. 号令台与补给点 -> `village`
5. 河滩水线 -> `water`
6. 塔架 / 栅栏 / 训练障碍主结构 -> `obstacle`

默认底仍为 `grass`。

## 为什么这样改

因为新版主稿最重要的三件事就是：

- 中线开阵
- 两翼成军
- 河滩边整军

旧 terrain spec 里的树林逻辑已经不再服务这张图，继续保留只会让图和玩法打架。

## 当前状态

第 3 关现在已经做到：

- 图和地形层同步
- 对照图和 terrain spec 同步
- 资源索引同步
- 正式主稿、运行底图和新版对照图已经导出

当前正确状态改为：

- `master locked`
- `logic synced`
- `enabled = false`

暂不直接启用，原因不是资源链还没成，而是仍需等待：

- 实机肉眼验收
- 与其他样板关一起确认默认底图路线

## 下一步

下一步不再是补逻辑，而是：

- 实机验收第 3 关可读性
- 决定是否将其直接启用
- 把同样的方法继续复制到第 5、6、7 关
