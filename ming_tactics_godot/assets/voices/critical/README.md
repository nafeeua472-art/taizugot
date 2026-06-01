# 暴击语音资源

请将以下文件放入本目录：

- `zhu_yuanzhang_crit_01.mp3`
- `tang_he_crit_01.mp3`
- `xu_da_crit_01.mp3`
- `chang_yuchun_crit_01.mp3`

第二批核心武将语音已在规则和生成脚本中预留，可继续生成：

- `deng_yu_crit_01.mp3`
- `zhu_wenzheng_crit_01.mp3`
- `li_wenzhong_crit_01.mp3`
- `mu_ying_crit_01.mp3`

游戏会在对应角色触发暴击时自动播放；文件缺失时会回退为只显示台词，不会中断战斗流程。

批量生成脚本：

- `D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\tools\generate_mimo_critical_voices.ps1`
- `D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\tools\generate_mimo_critical_voices.py`

当前脚本中的提示词已改为导演模式写法，按 `【角色】/【场景】/【指导】` 三段组织，优先解决“声调不对、表演太飘、男女声骨架不稳”这类问题。
