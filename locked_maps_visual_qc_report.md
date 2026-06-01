# 已锁底图统一启用结论报告

## 当前批次

### 当前默认正式底图批次

- 第 2 关 `投身濠州`
- 第 3 关 `濠州整军`
- 第 5 关 `和州取粮`
- 第 6 关 `采石渡口`
- 第 7 关 `集庆城外`
- 第 8 关 `应天安民`
- 第 10 关 `龙湾设伏`
- 第 11 关 `洪都驰援`

### 当前待验收锁图

- 暂无

## 当前状态

这一批已锁底图的统一静态复查与微调已经收完。  
当前结论不再是“待验收”，而是：

- 第 2、3、5、6、7、8、10、11 关已经形成当前默认正式底图批次
- 运行底图路径已接进游戏内绘制
- 后续如有调整，属于正常美术微修，而不是回到“是否启用”的阶段
- 第 11 关的首轮静态/实机 visual QA 已经收口，后续只继续记录微修项

## 合同收紧后的本轮复验焦点

虽然这一批已经不是“待启用”状态，但地图-地形合同最近又新增了“开局站位不能踩错地形”的检查。  
它额外抓出了第 5、7、11 关的 3 处点位漂移，规则侧现已修正；当前需要补的不是重新评估整批启用资格，而是做一轮短定点复验：

- 第 5 关：确认 `16,7` 的仓围内侧弓手位不会把仓门口径看散
- 第 7 关：确认 `16,6 / 16,10` 的墙头压制位不会被误读成踩河
- 第 11 关：确认 `12,8` 的桥侧外压位仍然贴着 bridge choke 发力

定点复验表：

- [第 5/7/11 关地图-地形合同定点复验表](D:/mingtaizu/ming_tactics_prototype_2026-05-18_06-41-02(1)/mission_05_07_11_runtime_focus_checklist.md)
- [第 5/7/11 关地图-地形合同定点复验结果](D:/mingtaizu/ming_tactics_prototype_2026-05-18_06-41-02(1)/mission_05_07_11_runtime_focus_review.md)

## 批次概览

| 关卡 | 当前状态 | 主稿 | 运行底图 | 对照图 |
| --- | --- | --- | --- | --- |
| 第 2 关 | 默认正式底图 | `mission_02_fullbase_master_v1.png` | `mission_02_fullbase_runtime_v1_704.png` | `mission_02_alignment_check_v2.png` |
| 第 3 关 | 默认正式底图 | `mission_03_fullbase_master_v1.png` | `mission_03_fullbase_runtime_v2_704.png` | `mission_03_alignment_check_v3.png` |
| 第 5 关 | 默认正式底图 | `mission_05_fullbase_master_v1.png` | `mission_05_fullbase_runtime_v1_704.png` | `mission_05_alignment_check_v2.png` |
| 第 6 关 | 默认正式底图 | `mission_06_fullbase_master_v1.png` | `mission_06_fullbase_runtime_v1_704.png` | `mission_06_alignment_check_v2.png` |
| 第 7 关 | 默认正式底图 | `mission_07_fullbase_master_v1.png` | `mission_07_fullbase_runtime_v1_704.png` | `mission_07_alignment_check_v2.png` |
| 第 8 关 | 默认正式底图 | `mission_08_fullbase_master_v1.png` | `mission_08_fullbase_runtime_v1_704.png` | `mission_08_alignment_check_v1.png` |
| 第 10 关 | 默认正式底图 | `mission_10_fullbase_master_v1.png` | `mission_10_fullbase_runtime_v1_704.png` | `mission_10_alignment_check_v2.png` |
| 第 11 关 | 默认正式底图 | `mission_11_fullbase_master_v1.png` | `mission_11_fullbase_runtime_v1_704.png` | `mission_11_alignment_check_v2.png` |

## 当前总览图

- [D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\assets\maps\locked_maps_runtime_contact_sheet_v4.png](D:/mingtaizu/ming_tactics_prototype_2026-05-18_06-41-02(1)/ming_tactics_godot/assets/maps/locked_maps_runtime_contact_sheet_v4.png)

## 统一结论

基于运行底图 contact sheet、微调收口和规则侧运行验证，这一批现在统一收口为 **当前默认正式底图批次**：

| 关卡 | 当前建议 | 备注 |
| --- | --- | --- |
| 第 2 关 | 默认启用 | 营寨对峙、营门、林侧活路都成立；蓝旗营心已提亮 |
| 第 3 关 | 默认启用 | 校场整军身份稳定，中线、两翼、号令中心都能读出来 |
| 第 5 关 | 默认启用 | 左中右三段式最稳，粮仓夺取主题清楚 |
| 第 6 关 | 默认启用 | 抢渡身份成立；桥头已重新压成主入口，码头退回配角 |
| 第 7 关 | 默认启用 | 攻城门身份成立；外侧逼近区已补厚，门道主压线仍清楚 |
| 第 8 关 | 默认启用 | 城内安民、主街、府衙镇心已经成立；后续试玩只记录微修项 |
| 第 10 关 | 默认启用 | 静态总览下已能和抢渡、城内图拉开身份；芦苇水湾口袋、水寨退路和侧腰伏击点成立，后续试玩只记录微修项 |
| 第 11 关 | 默认启用 | 首轮 in-game visual QA 已收口；蓝旗城心、桥口门楼 choke 和右侧敌压三块职责稳定成立，后续试玩只记录微修项 |

## 当前优先建议

下一步不再是“要不要启用”，而是：

1. 把这批状态正式当作当前默认路线
2. 先完成第 5、7、11 关这轮定点复验，再把结果作为微修项并入常规试玩记录
3. 新出图关卡继续沿用这一套主稿 -> 运行底图 -> 对照图 -> 默认启用的流程
4. 第 8 关已并入默认正式底图批次，后续只按微修项滚动记录
5. 第 10 关已并入默认正式底图批次，后续只按微修项滚动记录
6. 第 11 关已并入默认正式底图批次，后续只按微修项滚动记录

## 下一步

1. 先按定点复验表快速过第 5、7、11 关
2. 把这 3 关的复验结论并入常规实机微修记录
3. 后续试玩中继续记录第 10、11 关微修项
4. 把同样口径复制到后续正式锁图关卡
5. 再回头决定 TileMapLayer 是否还有必要争默认路线
6. 后续新锁图继续沿用“主稿 -> 运行底图 -> 对照图 -> 默认启用”的收口节奏
