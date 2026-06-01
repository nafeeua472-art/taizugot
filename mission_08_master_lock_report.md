# 第 8 关正式锁图说明

## 关卡

第 8 关 `应天安民`

## 本次锁定资源

- 主稿：[D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\assets\maps\mission_08\mission_08_fullbase_master_v1.png](D:/mingtaizu/ming_tactics_prototype_2026-05-18_06-41-02(1)/ming_tactics_godot/assets/maps/mission_08/mission_08_fullbase_master_v1.png)
- 运行底图：[D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\assets\maps\mission_08\mission_08_fullbase_runtime_v1_704.png](D:/mingtaizu/ming_tactics_prototype_2026-05-18_06-41-02(1)/ming_tactics_godot/assets/maps/mission_08/mission_08_fullbase_runtime_v1_704.png)
- 对照图：[D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\assets\maps\mission_08\mission_08_alignment_check_v1.png](D:/mingtaizu/ming_tactics_prototype_2026-05-18_06-41-02(1)/ming_tactics_godot/assets/maps/mission_08/mission_08_alignment_check_v1.png)
- 当前第一顺位候选原图：[D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\assets\maps\mission_08\mission_08_fullbase_candidate_v4_raw.png](D:/mingtaizu/ming_tactics_prototype_2026-05-18_06-41-02(1)/ming_tactics_godot/assets/maps/mission_08/mission_08_fullbase_candidate_v4_raw.png)

## 为什么这一版可以先锁

第 8 关到 V4 为止，最关键的三件事都已经立住了：

1. 左侧蓝旗起手区终于成立  
   不再只是边街，而更像“先把秩序站住”的落脚区。

2. 主街压府衙这条主线成立  
   玩家第一眼能看懂应该沿主街往府衙镇心点压。

3. 府衙前场终于像真正的城心  
   这关争的是镇府衙、稳主街、压街口，而不是重复打一遍攻城战。

## 当前状态

这一版现在进入与第 2、3、5、6、7 关此前相同的状态：

- `master locked`
- 先接入索引和测试
- 暂不直接并入默认正式底图批次
- 等下一轮统一静态/实机验收后，再决定是否正式启用

## 当前索引口径

Mission 8 本次锁图后应进入：

- `enabled = false`
- `redesign_status = selected_master_pending_visual_qc`
- `scaled_base` 已登记
- `alignment_check` 已登记

## 后续工作

1. 把 Mission 8 加入待验收锁图批次
2. 后续统一做 contact sheet / 启用建议
3. 若无明显问题，再把它推进到默认正式底图批次
