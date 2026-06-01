# Ming Tactics Prototype 0.46

Godot project path:

`D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot`

Local plan:

`task_plan.md`

Open with:

`D:\Godot\Godot_4.6.2\Godot_v4.6.2-stable_win64.exe`

## Playable Scope

- Greybox battle for 第 1 关：乱世求生.
- Greybox battle for 第 2 关：投身濠州.
- Greybox battle for 第 3 关：濠州整军.
- Greybox battle for 第 4 关：滁州保卫战.
- Greybox battle for 第 5 关：和州取粮.
- Greybox battle for 第 6 关：采石渡口.
- Greybox battle for 第 7 关：集庆城外.
- Greybox battle for 第 8 关：应天安民.
- Greybox battle for 第 9 关：应天整军.
- Greybox battle for 第 10 关：龙湾设伏.
- Mission 1 player units: 朱元璋, 汤和.
- Mission 2 player units: 朱元璋, 汤和, 3 militia units.
- Mission 3 player units: 朱元璋, 汤和, 徐达, 常遇春.
- Mission 4 player units: 朱元璋, 汤和, 徐达, 常遇春, 义军.
- Mission 5 player units: 朱元璋, 汤和, 徐达, 常遇春, 义军枪兵.
- Mission 6 player units: 朱元璋, 汤和, 徐达, 常遇春, 义军枪兵, with 义军弓手 as reserve.
- Mission 7 player units: 朱元璋, 汤和, 徐达, 常遇春, 义军枪兵, with 义军弓手 as reserve.
- Mission 8 player units: 朱元璋, 汤和, 徐达, 常遇春, 义军枪兵, 义军弓手.
- Mission 9 player units: 朱元璋, 汤和, 徐达, 常遇春, 义军枪兵, 义军弓手.
- Mission 10 player units: 朱元璋, 汤和, 徐达, 常遇春, 义军枪兵, 义军弓手, with 义军 as reserve.
- Implemented: square grid, terrain, cursor, move range, movement, melee attack, HP, enemy approach AI, player/enemy turns, victory and defeat.
- Implemented attack preview: when choosing an attack target, the status panel shows damage, remaining HP, and defeat prediction.
- Implemented click action menu: clicking a player unit opens a small menu near the mouse and immediately shows the movement range; if an adjacent enemy can be attacked, Attack appears in the same menu and red target cells are shown.
- Implemented command order: 朱元璋 can spend command points on 稳住阵脚 to heal wounded living player units within 2 tiles of Zhu; green tiles show the command range.
- Implemented capture objective: mission 2 can be won by occupying the red enemy flag or defeating the enemy commander; losing the blue allied flag causes defeat.
- Mission 2 enemies prioritize the blue allied flag, creating defensive pressure.
- Mission titles, victory conditions, defeat conditions, optional objectives, teaching focus, starting units, starting HP, flag cells, cursor starts, terrain layers, and opening battlefield text now come from `scripts/mission_rules.gd`, matching the project book direction.
- Implemented dialogue greybox: mission 1 and mission 2 now have opening, mid-battle turn event, victory, and defeat dialogue in a bottom dialogue panel.
- Implemented settlement greybox: victory now shows 武勋, 仁义, and 军纪 grades, plus a reward placeholder for future experience, silver, and treasure.
- Implemented growth greybox: units now have class labels, level, and EXP; player attacks gain EXP, defeating enemies grants a larger reward, and 100 EXP triggers a basic level-up.
- Implemented camp greybox: press C to open a mission prep panel with objectives, command points, and the current player roster.
- Implemented item greybox: wounded player units with stock can use 道具：干粮 from the action menu to heal themselves and spend their action.
- Implemented equipment greybox: player units can carry starter weapons/armor, equipment modifies combat attack/defense, and roster/camp text shows equipment names.
- Implemented ranged attack greybox: bows and archer units can attack targets up to 2 tiles away; red target cells and attack preview use the unit's current range.
- Implemented enemy ranged attack greybox: enemy archers now use the same range rules during enemy turns and can shoot from 2 tiles away.
- Implemented counterattack greybox: surviving defenders counter when their own range can reach the attacker; attack preview and combat log show counter damage.
- Implemented hit-rate greybox: terrain evasion affects hit chance, attack preview shows hit rate, and combat logs show hits or misses.
- Implemented terrain recovery greybox: wounded player units standing on village tiles recover HP at the start of the next player turn, and the terrain panel now shows defense, evasion, and recovery effects.
- Implemented concrete settlement rewards: victory reports now calculate party EXP, silver, and perfect-grade treasure rewards instead of showing a placeholder; party EXP is applied to player-unit growth after victory.
- Implemented innate skill greybox: 朱元璋 has 洪武之治 turn-start HP recovery, 汤和 has 铁壁 damage reduction, and roster/camp text shows innate skills.
- Implemented mission 3 greybox: 徐达 and 常遇春 join the roster in 濠州整军, with new terrain, dialogue, enemies, and N-key cycling through three missions.
- Implemented mission 4 greybox: 滁州保卫战 adds a defense objective, blue-flag pressure, Yuan vanguard boss, split enemy approach, village supply point, dialogue, and settlement rewards.
- Implemented mission 5 greybox: 和州取粮 adds a grain-store capture objective, red-flag victory, guard boss, approach woods, grain village supply tiles, dialogue, camp advice, and settlement rewards.
- Implemented mission 6 greybox: 采石渡口 adds a crossing capture objective, water-constrained roads, far-bank archers, guard boss, reserve candidate, dialogue, camp advice, and settlement rewards.
- Improved campaign continuity: mission data now includes campaign progression text, and the camp panel shows how each battle connects to the larger朱元璋 uprising arc.
- Implemented campaign save/load rules: campaign state can serialize to JSON text and load back with field sanitization; camp now shows save/load readiness.
- Implemented file save/load greybox: in camp, S saves campaign progress to `user://campaign_save.json`, and L loads it back into the current mission.
- Implemented mission 7 greybox: 集庆城外 adds a city-gate capture objective, moat-like water lanes, gate defenders, archers, reserve candidate, dialogue, camp advice, and settlement rewards.
- Improved mission navigation readability: the status panel now shows current mission progress, such as `关卡 9/9`.
- Implemented mission 8 greybox: 应天安民 adds a city-order objective, yamen red flag, street roads, city village tiles, residual Yuan defenders, discipline-focused dialogue, camp advice, and settlement rewards.
- Improved mission data plumbing: total mission count now comes from `mission_rules.gd`, so mission cycling and status progress follow the data table.
- Improved victory guidance: victory text now says `按 N 下一关`, matching the actual mission cycle.
- Improved camp reward feedback: camp now previews the all-grade-A victory reward for the current mission.
- Implemented mission 9 greybox: 应天整军 adds a city-defense objective, blue-flag survival win, remnant leader boss, defensive AI pressure, dialogue, camp advice, and settlement rewards.
- Refactored mission objective checks into helper functions for capture, blue-flag defeat, and holdout victory.
- Implemented mission 10 greybox: 龙湾设伏 adds a water-fort capture objective, central waterway, ambush woods, Chen vanguard boss, reserve candidate, dialogue, camp advice, and settlement rewards.
- Simplified mission loading: the main scene now loads terrain and setup directly by mission id, so new mission data no longer needs one-off loader functions.
- Moved boss-defeat victory text into mission rules, keeping the battle-end loop smaller as more missions are added.
- Improved camp formation greybox: camp now shows deployment plan, player count, mission-specific formation advice, and saved campaign roster growth.
- Implemented interactive deployment greybox: during turn 1 before any player action, camp number keys can move non-leader player units between deployed and reserve status.
- Improved deployment rules: missions can define reserve units and deployment limits; mission 5 now offers a reserve archer candidate.
- Implemented active skill greybox: 朱元璋 can use 技能：安众号令 from the skill button or action menu, spending 1 command point to heal nearby allies and consume his action.
- Implemented triggered skill greybox: 常遇春 has 万人敌, gaining attack after defeating enemies, up to a capped bonus.
- Implemented Xu Da active skill greybox: 徐达 has 破阵摧坚, spending 1 command point to make his next attack deal double damage.
- Implemented campaign inventory greybox: settlement silver, treasures, and cleared missions are stored in campaign state and shown in camp/victory text.
- Implemented roster carryover greybox: surviving player units save level, EXP, max HP, attack, defense, and skill growth into campaign state and reuse it when they appear in later missions.
- Improved camp readability: prep text now separates mission goals, campaign inventory, roster, and mission-specific advice.
- Improved battlefield readability: units now show short identity markers, leader/boss rings, skill-state badges, and flag cells show defend/capture labels.
- Improved combat preview feedback: attack previews now explain Break Array, Iron Wall, and Wanren Enemy state effects when relevant.
- Improved battle log readability: combat log lines are tagged as skill, reward, growth, battle result, or normal battle events.

## Controls

- Mouse move: move cursor over board tiles.
- Left click a player unit: open the mouse action menu and show its movement range; selecting 朱元璋 also shows the green 稳住阵脚 range.
- If a wounded unit has 干粮, choose 道具：干粮 from the action menu to recover HP.
- Left click a blue move tile or red enemy target: confirm movement or attack.
- During dialogue: left click or Enter/Space advances; right click or Q/Escape skips.
- C: open or close the camp panel.
- In camp, before acting on turn 1: press number keys to switch non-leader units between deployed and reserve.
- In camp: S saves campaign progress; L loads campaign progress.
- Right click: cancel selection, or wait when choosing an attack.
- E, the command button, or 朱元璋's action menu: use 稳住阵脚.
- Skill button, or 朱元璋's action menu: use 安众号令.
- N: cycle through missions 1/2/3/4/5/6/7/8/9/10.
- Arrow keys or WASD: move cursor.
- Enter or Space: select, move, confirm attack.
- Q or Escape: cancel selection, or wait when choosing an attack.
- R: restart battle.

## Verification

Run tests:

`godot --headless --path .\ming_tactics_godot --script res://tests/test_runner.gd`
