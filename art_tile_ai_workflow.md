# 关卡整图 AI 生成与分层 PNG 流程

## 目标

每个关卡先生成一张完整战场主稿，再按需要导出运行底图或拆少量辅助层。逻辑仍由 `terrain_grid` 控制，整图只负责美术表现。

## 当前产物

- 第 1 关候选整图：`ming_tactics_godot/assets/maps/mission_01/mission_01_full_ai_v2.png`
- 第 1 关 704x576 运行底图：`ming_tactics_godot/assets/maps/mission_01/mission_01_full_ai_v2_704.png`
- 第 1 关逻辑对照图：`ming_tactics_godot/assets/maps/mission_01/mission_01_alignment_check_v2.png`
- 分层整图索引：`ming_tactics_godot/data/art/mission_map_layers.json`
- 分层读取规则：`ming_tactics_godot/scripts/map_art_rules.gd`

## 当前接入方式

当前不再把整体图硬裁为默认瓦片。TileMapLayer 预览层继续使用稳定的 `assets/tiles`。

正式战场默认仍使用手绘灰盒地图。某关整图只有在 `mission_map_layers.json` 中 `enabled=true` 后，才会替换该关底图。

## 风险

- 主稿必须严格服务 22x18 棋盘，否则逻辑地形和视觉地形会互相打架。
- 当前建议先画 `1408x1152` 主稿，再导出 `704x576` 运行底图。
- PNG 分层图不能改变单位、移动、攻击、AI 的格子逻辑。
- 细节过多时，战棋单位和范围标识可能被背景干扰。

## 下一步

1. 按 `1408x1152` 主稿标准继续推进样板关。
2. 主稿稳定后再导出 `704x576` 运行底图。
3. 通过对照图验收后，在 `mission_map_layers.json` 中启用对应关卡整图。
4. 辅助层只在确有必要时再拆。
