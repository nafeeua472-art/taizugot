---
name: mission-layered-map-art
description: Use this skill whenever the user wants to create, revise, validate, or integrate per-mission battlefield map art for the Taizu SRPG Godot project. It turns a mission's logical terrain grid into a one-piece AI battlefield background, creates grid alignment checks, prepares PNG layer folders, and keeps the map disabled until visual QA passes.
---

# Mission Layered Map Art

Use this workflow for `太祖立志传` / `ming_tactics_godot` battlefield maps when the goal is one complete per-mission PNG background with optional PNG layers, not tile slicing.

## Core Rule

Keep gameplay logic and visual art separate:

- `terrain_grid` / mission rules remain the source of truth for movement, AI, terrain bonuses, and objectives.
- The generated map is a visual layer only.
- Do not enable a generated map as the default battlefield background until its alignment check and in-game readability pass.

## Workflow

1. Read the mission terrain spec from `ming_tactics_godot/scripts/mission_rules.gd`.
2. Read the mission identity from `ming_tactics_godot/data/art/mission_map_designs.json`:
   - archetype
   - visual landmark
   - tactical question
   - redesign notes
   - season
3. Translate terrain logic into a hidden 22x18 composition brief:
   - road rows/columns/rects
   - water rows/columns/rects
   - forest patches
   - village/camp/city cells
   - flags or important objectives if they affect composition
4. Choose or confirm the mission season from `data/art/mission_map_layers.json`:
   - use `season_id` on the mission entry when it exists
   - if absent there, use the season from `mission_map_designs.json`
   - use `season_policy.profiles` for palette and visual notes
   - if a season is not yet assigned, choose one that supports the story beat and add it to the mission entry
5. Generate a full orthographic battlefield image with image generation:
   - no visible grid
   - no characters
   - no UI
   - no labels or watermark
   - terrain must align to the hidden grid
   - season must affect palette, vegetation, ground moisture, water tone, and atmosphere
   - season must not hide or alter terrain logic
6. Save the generated original to:
   - `ming_tactics_godot/assets/maps/mission_##/mission_##_full_ai_vN.png`
7. Produce a scaled project background:
   - current board: `22 x 18`
   - current tile size: `32`
   - target PNG size: `704 x 576`
   - save as `mission_##_full_ai_vN_704.png`
8. Produce an alignment check image:
   - overlay the 22x18 grid
   - tint logical terrain cells
   - label terrain classes with short letters:
     - `R` road
     - `W` water
     - `F` forest
     - `V` village/camp
   - save as `mission_##_alignment_check_vN.png`
9. Review the alignment image before enabling anything:
   - visual roads must sit under road cells
   - water must not appear in non-water logic cells
   - villages must not appear outside village logic cells
   - forests must sit mostly under forest logic cells
   - decorative details must not confuse terrain meaning
   - seasonal effects must not reduce terrain readability
10. Create or update the layer folder:
   - `assets/maps/mission_##/layers_vN/base.png`
   - `water.png`
   - `roads.png`
   - `structures.png`
   - `details.png`
   - `atmosphere.png`
   - `alignment_check.png`
11. Register the candidate in `data/art/mission_map_layers.json`.
12. Keep `enabled=false` until visual QA passes in Godot.

## Map Identity First

Do not generate from terrain rectangles alone. The generated image will feel generic if it only follows roads, forests, water, and village cells.

Always build the prompt around these fields from `mission_map_designs.json`:

- `archetype`: the tactical map type, such as escape, camp duel, drill ground, stronghold defense, supply capture, river crossing, siege gate, urban order, or ambush water.
- `visual_landmark`: the memorable thing the player should recognize immediately.
- `tactical_question`: what the player is meant to think about on this map.
- `redesign_notes`: what the old grid is failing to express and how to push the new art/design.

The terrain spec is still required, but it should support the identity instead of replacing it.

## Season Policy

Use seasons as story and readability tools, not simple recolors:

- `late_summer`: humid yellow-green countryside, heavy vegetation, dusty or cracked paths.
- `early_autumn`: yellow-green fields, dry packed earth, light fallen leaves, clear roads.
- `late_autumn`: sparse trees, harvested fields, colder gray-brown mood, good for sieges and grim marches.
- `winter`: cold gray-brown, frost or thin snow, bare trees; snow must not erase roads or water boundaries.
- `rainy`: wet mud, dark greens, fuller water, riverbanks and wetlands more prominent; avoid overly dark maps.

Season selection guidance:

- Early survival or village missions can use late summer or early autumn.
- Training and camp missions read well in early autumn.
- Defensive siege missions can use late autumn, winter, or rainy depending on the story beat.
- River crossings and water battles benefit from rainy or late summer humidity.
- Do not reuse the same palette for many consecutive missions unless the story intentionally covers a short campaign window.

## Prompt Template

Use this prompt shape and replace the mission-specific layout:

```text
Create a complete top-down tactical SRPG battlefield background for a 22 columns by 18 rows grid, exact orthographic map, no visible grid lines, no characters, no UI, no labels, no text, no watermark.

This is Mission [number] "[mission title]" for an early Ming / Zhu Yuanzhang uprising war game, but do not include text.

Mission identity:
- Archetype: [archetype description from mission_map_designs.json].
- Visual landmark: [visual_landmark].
- Tactical question: [tactical_question].
- Redesign notes: [redesign_notes].

Follow this hidden grid layout very strictly:
- Canvas corresponds to 22 columns x 18 rows. Terrain must align to those hidden grid areas.
- Base terrain: [mission atmosphere].
- Season: [season label and palette/visual notes from mission_map_layers.json].
- [terrain rule 1]
- [terrain rule 2]
- [terrain rule 3]
- IMPORTANT: Do not place [misleading structures] outside the specified cells.

Style: painterly historical Chinese strategy game map, late Yuan / early Ming atmosphere, muted earthy colors, clear terrain separation, single PNG background for Godot SRPG, cleanly readable under unit markers and movement overlays.
```

## Quality Gate

Reject or revise the generated image if:

- logical water and visual water do not overlap
- logical roads are not visually readable
- village-like structures appear outside village/camp/city logic cells
- dense details compete with units, flags, ranges, or text markers
- seasonal effects make roads, water, forest, or objective areas ambiguous
- the map only looks good as art but fails as a tactical board

## Integration Notes

- Use `map_art_rules.gd` and `mission_map_layers.json` for registration.
- `enabled=false` means the candidate is documented but not active in-game.
- A map may start as a single `base.png`; later split real art into `water/roads/structures/details/atmosphere`.
- Keep TileMapLayer stable tiles available as a fallback and editor preview path.

## Current Project Example

Mission 1 V3 is the current reference implementation:

- `assets/maps/mission_01/mission_01_full_ai_v3.png`
- `assets/maps/mission_01/mission_01_full_ai_v3_704.png`
- `assets/maps/mission_01/mission_01_alignment_check_v3.png`
- `assets/maps/mission_01/layers_v3/`

It is registered but remains disabled until in-game readability is approved.
