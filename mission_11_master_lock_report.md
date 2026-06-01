# 第 11 关正式主稿锁定报告

## 对象

- 主稿：
  `ming_tactics_godot/assets/maps/mission_11/mission_11_fullbase_master_v1.png`
- 运行底图：
  `ming_tactics_godot/assets/maps/mission_11/mission_11_fullbase_runtime_v1_704.png`
- 对照图：
  `ming_tactics_godot/assets/maps/mission_11/mission_11_alignment_check_v2.png`
- 来源候选：
  `ming_tactics_godot/assets/maps/mission_11/mission_11_fullbase_candidate_v2_raw.png`

## 锁定结论

第 11 关 `洪都驰援` 已从 V2 候选图推进到当前正式主稿版本。

这次锁定先把资源链补齐到可验收状态，后续首轮静态/实机 visual QA 已完成收口：

- 正式主稿尺寸对齐到 `1408x1152`
- 运行底图导出到 `704x576`
- 对照检查图更新到 V2
- 资源索引和规则测试同步切到 `selected_master_pending_visual_qc`
- 当前已进一步升级为 `default_runtime_base_enabled / enabled_as_default_formal_base`

## 为什么这一版可以先锁

1. 中桥口已经像真正会被顶开的守城 choke，而不是单纯一座横桥。
2. 左中城心、蓝旗核心和城内主路的主次已经成立。
3. 右侧敌压区已经更像贴水边桥头外压，能和第 7、10、12 关拉开身份。
4. 继续无止境出候选图的收益开始下降，现在更值钱的是进入静态和实机验收。

## 验收收口后的当前口径

第 11 关当前为：

- `enabled = true`
- `redesign_status = default_runtime_base_enabled`
- `visual_qc_recommendation = enabled_as_default_formal_base`

守城图的城墙、桥口、水线和标识密度确实偏高，但首轮静态/实机 visual QA 已确认以下三点成立：

- 蓝旗城心不会被城内细节和雨痕吞掉
- 桥口 choke 在单位圆点、血条和范围覆盖后仍然最醒目
- 右侧敌压区不会被拒马、墙边杂物和旗杆盖得过碎
- 水面、湿岸、可走路面和不可走边界与 terrain spec 保持一致

## 下一步

1. 将 Mission 11 作为当前默认正式底图继续投入试玩
2. 后续只记录轻微微调项，不再回到“是否默认启用”的阶段
3. 把同样收口节奏继续复制到后续正式锁图关卡
