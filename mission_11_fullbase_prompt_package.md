# 第 11 关一体成型底图提示包

## 中文导演提示

为一款 2D SRPG 战棋游戏绘制一张俯视角一体成型战场底图，主题是元末明初的洪都守城。画面比例按 22x18 棋盘设计，正式主稿目标为 1408x1152，运行时会缩放到 704x576。

这不是攻城方冲城门，而是朱文正守洪都：左中区域是城心蓝旗和守备核心，中部是桥口与门楼窄道，右中是陈军压迫区，上下与中右有湖汊水网切割路线。整体是雨季、湿泥、冷水、城墙和桥口压力。玩家应一眼看出：桥口、湖汊、城心三条线都要守住。

画面必须有清楚的可走路面、不可走水面、城墙/门楼、桥口、城内守备据点、右侧敌军压迫区。不要画成开阔湖面水战，不要画成诱敌伏击水湾，也不要画成我军攻城门。风格保持写实俯视战棋底图，细节丰富但格子可读，单位和旗帜覆盖后仍然清楚。

## English Prompt

Top-down 2D SRPG tactical battlefield map, late Yuan / early Ming Chinese siege defense at Hongdu. Design for a 22x18 square tactical grid, master image 1408x1152, later downscaled to 704x576.

This is not an attacking siege map. It is Zhu Wenzheng defending Hongdu. The left-middle area is the city-heart blue flag defense point, the center is a narrow bridge gate and gatehouse choke point, the right-middle area is the enemy pressure zone, and the top, bottom, and right side are cut by rainy-season lake inlets and waterways. The battlefield must communicate three defensive breaths: bridge gate, lake inlets, city heart.

Use a rainy, muddy, cold-water atmosphere with Chinese city walls, gatehouse, wooden bridges, wet roads, defensive banners, and enemy pressure outside the gate. Clear walkable paths, blocked water, walls, bridge choke, city defense point, and enemy approach zone. Do not make it an open naval battle, do not make it an ambush reed bay, and do not make it a player attacking a city gate. Rich realistic top-down tactical map, but readable under unit circles, HP bars, flags, and movement overlays.

## Negative Prompt

- no open lake battle
- no ambush pocket reed bay as the main identity
- no player-side assault on a city gate
- no huge empty water surface
- no modern buildings
- no fantasy magic structures
- no excessive fog covering paths
- no decorative clutter hiding the grid logic
