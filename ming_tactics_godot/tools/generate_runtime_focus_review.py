from __future__ import annotations

import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


BOARD_WIDTH = 22
BOARD_HEIGHT = 18
LEGEND_WIDTH = 420
PADDING = 20
ROOT = Path(__file__).resolve().parents[2]
PROJECT_ROOT = ROOT / "ming_tactics_godot"
FONT_PATH = Path(r"C:\Windows\Fonts\msyh.ttc")


MISSION_REVIEW_CONFIG = {
    5: {
        "title": "第 5 关 和州取粮",
        "runtime_base": PROJECT_ROOT / "assets/maps/mission_05/mission_05_fullbase_runtime_v1_704.png",
        "focus_units": {
            103: "元军弓手 103 修正到 16,7，应该读成仓围内侧压制位。",
        },
        "focus_cells": [
            {"cell": (15, 9), "label": "仓门主入口 15,9", "color": (255, 200, 0, 220)},
            {"cell": (18, 9), "label": "红旗命脉 18,9", "color": (220, 70, 70, 220)},
        ],
        "checks": [
            "16,7 看起来像仓围内侧，不像踩在栅栏或屋顶上。",
            "15,9 仍然是最清楚的唯一活口。",
            "北/右/下三侧仓围仍像硬封口，没有多开口子。",
        ],
        "summary": "目标：确认弓手移入仓内后，仓门仍是唯一主入口。",
    },
    7: {
        "title": "第 7 关 集庆城外",
        "runtime_base": PROJECT_ROOT / "assets/maps/mission_07/mission_07_fullbase_runtime_v1_704.png",
        "focus_units": {
            103: "城墙弓手 103 位于 16,6，应读成墙头压制位。",
            104: "城墙弓手 104 位于 16,10，应读成墙头压制位。",
        },
        "focus_cells": [
            {"cell": (17, 8), "label": "门道主压线", "color": (255, 200, 0, 220)},
            {"cell": (18, 8), "label": "红旗门根 18,8", "color": (220, 70, 70, 220)},
        ],
        "checks": [
            "16,6 / 16,10 必须像墙头，不像踩河。",
            "门道 17-18 列仍是唯一主推进线。",
            "外侧逼近、墙头火力、门根推进三层压力要分得开。",
        ],
        "summary": "目标：确认补成可站立格后，墙头压力保留，但没有偷长出第二条推进路。",
    },
    11: {
        "title": "第 11 关 洪都驰援",
        "runtime_base": PROJECT_ROOT / "assets/maps/mission_11/mission_11_fullbase_runtime_v1_704.png",
        "focus_units": {
            101: "陈军水卒 101 修正到 12,8，应该读成桥侧外压位。",
        },
        "focus_cells": [
            {"cell": (5, 10), "label": "蓝旗城心 5,10", "color": (70, 120, 255, 220)},
            {"cell": (11, 9), "label": "桥口 choke", "color": (255, 200, 0, 220)},
            {"cell": (17, 10), "label": "右侧敌压块", "color": (220, 70, 70, 220)},
        ],
        "checks": [
            "12,8 要像桥侧外岸压迫位，不像还踩在水里。",
            "桥口和门楼仍应比大水面更先抓眼。",
            "12,8 是桥侧前顶，不应抢走 16-18,9-11 的主压力块。",
        ],
        "summary": "目标：确认桥侧前顶修正后，桥口 choke 与三线压力关系没有散。",
    },
}


def main() -> None:
    setups = _load_json(PROJECT_ROOT / "data/missions/mission_setup_units.json")
    bases = _load_json(PROJECT_ROOT / "data/missions/mission_setups_base.json")
    output_paths: list[Path] = []

    for mission_id, config in MISSION_REVIEW_CONFIG.items():
        image = _build_review_image(mission_id, config, setups[str(mission_id)], bases[str(mission_id)])
        output_path = ROOT / f"mission_{mission_id:02d}_runtime_focus_review.png"
        image.save(output_path)
        output_paths.append(output_path)

    for output_path in output_paths:
        print(output_path)


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _build_review_image(mission_id: int, config: dict, setup: dict, base: dict) -> Image.Image:
    runtime_base = Image.open(config["runtime_base"]).convert("RGBA")
    cell_width = runtime_base.width / BOARD_WIDTH
    cell_height = runtime_base.height / BOARD_HEIGHT

    canvas = Image.new(
        "RGBA",
        (runtime_base.width + LEGEND_WIDTH + PADDING * 3, runtime_base.height + PADDING * 2),
        (18, 20, 24, 255),
    )
    canvas.alpha_composite(runtime_base, (PADDING, PADDING))

    overlay = Image.new("RGBA", runtime_base.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    _draw_grid(draw, runtime_base.size, cell_width, cell_height)
    _draw_flags(draw, base, cell_width, cell_height)
    _draw_units(draw, setup["units"], cell_width, cell_height, config["focus_units"])
    _draw_focus_cells(draw, config["focus_cells"], cell_width, cell_height)
    canvas.alpha_composite(overlay, (PADDING, PADDING))

    legend = ImageDraw.Draw(canvas)
    title_font = ImageFont.truetype(str(FONT_PATH), 28)
    body_font = ImageFont.truetype(str(FONT_PATH), 18)
    small_font = ImageFont.truetype(str(FONT_PATH), 16)

    text_x = runtime_base.width + PADDING * 2
    text_y = PADDING
    legend.text((text_x, text_y), config["title"], font=title_font, fill=(245, 245, 245, 255))
    text_y += 46
    legend.text((text_x, text_y), config["summary"], font=body_font, fill=(220, 220, 220, 255))
    text_y += 42

    legend.text((text_x, text_y), "重点单位", font=body_font, fill=(255, 210, 110, 255))
    text_y += 30
    for unit_id, label in config["focus_units"].items():
        unit = next(unit for unit in setup["units"] if int(unit["id"]) == int(unit_id))
        legend.text(
            (text_x, text_y),
            f"- {label} 当前坐标 {unit['pos'][0]},{unit['pos'][1]}",
            font=small_font,
            fill=(230, 230, 230, 255),
        )
        text_y += 26

    text_y += 10
    legend.text((text_x, text_y), "重点观察", font=body_font, fill=(255, 210, 110, 255))
    text_y += 30
    for line in config["checks"]:
        legend.text((text_x, text_y), f"- {line}", font=small_font, fill=(230, 230, 230, 255))
        text_y += 26

    text_y += 8
    legend.text((text_x, text_y), "图例", font=body_font, fill=(255, 210, 110, 255))
    text_y += 28
    legend.text((text_x, text_y), "蓝框：我方旗点", font=small_font, fill=(130, 170, 255, 255))
    text_y += 24
    legend.text((text_x, text_y), "红框：敌方焦点 / 红旗", font=small_font, fill=(255, 120, 120, 255))
    text_y += 24
    legend.text((text_x, text_y), "黄框：门道 / choke / 主入口", font=small_font, fill=(255, 220, 120, 255))
    text_y += 24
    legend.text((text_x, text_y), "黄圈：本轮修正过的重点单位", font=small_font, fill=(255, 220, 120, 255))
    text_y += 24
    legend.text((text_x, text_y), "小圆点：其余开局单位", font=small_font, fill=(220, 220, 220, 255))
    text_y += 34
    legend.text((text_x, text_y), f"Mission {mission_id} runtime focus review", font=small_font, fill=(140, 150, 165, 255))

    return canvas


def _draw_grid(draw: ImageDraw.ImageDraw, size: tuple[int, int], cell_width: float, cell_height: float) -> None:
    width, height = size
    for x in range(BOARD_WIDTH + 1):
        px = round(x * cell_width)
        draw.line([(px, 0), (px, height)], fill=(255, 255, 255, 42), width=1)
    for y in range(BOARD_HEIGHT + 1):
        py = round(y * cell_height)
        draw.line([(0, py), (width, py)], fill=(255, 255, 255, 42), width=1)


def _draw_flags(draw: ImageDraw.ImageDraw, base: dict, cell_width: float, cell_height: float) -> None:
    player_flag = tuple(base.get("player_flag_cell", [-1, -1]))
    enemy_flag = tuple(base.get("enemy_flag_cell", [-1, -1]))
    if player_flag != (-1, -1):
        _draw_cell_outline(draw, player_flag, cell_width, cell_height, (70, 120, 255, 255), width=4)
    if enemy_flag != (-1, -1):
        _draw_cell_outline(draw, enemy_flag, cell_width, cell_height, (220, 70, 70, 255), width=4)


def _draw_units(
    draw: ImageDraw.ImageDraw,
    units: list[dict],
    cell_width: float,
    cell_height: float,
    focus_units: dict[int, str],
) -> None:
    for unit in units:
        cell = tuple(unit["pos"])
        faction = str(unit.get("faction", "enemy"))
        is_focus = int(unit["id"]) in focus_units
        fill = (75, 150, 255, 220) if faction == "player" else (225, 90, 90, 220)
        outline = (255, 220, 110, 255) if is_focus else (20, 20, 24, 220)
        radius = 11 if is_focus else 8
        center_x = round((cell[0] + 0.5) * cell_width)
        center_y = round((cell[1] + 0.5) * cell_height)
        draw.ellipse(
            [(center_x - radius, center_y - radius), (center_x + radius, center_y + radius)],
            fill=fill,
            outline=outline,
            width=3 if is_focus else 2,
        )
        if bool(unit.get("leader", False)) or bool(unit.get("boss", False)):
            ring_color = (255, 255, 255, 255) if bool(unit.get("leader", False)) else (255, 200, 0, 255)
            draw.ellipse(
                [(center_x - radius - 5, center_y - radius - 5), (center_x + radius + 5, center_y + radius + 5)],
                outline=ring_color,
                width=2,
            )


def _draw_focus_cells(
    draw: ImageDraw.ImageDraw,
    focus_cells: list[dict],
    cell_width: float,
    cell_height: float,
) -> None:
    for entry in focus_cells:
        _draw_cell_outline(draw, entry["cell"], cell_width, cell_height, entry["color"], width=4)


def _draw_cell_outline(
    draw: ImageDraw.ImageDraw,
    cell: tuple[int, int],
    cell_width: float,
    cell_height: float,
    color: tuple[int, int, int, int],
    width: int,
) -> None:
    x0 = round(cell[0] * cell_width)
    y0 = round(cell[1] * cell_height)
    x1 = round((cell[0] + 1) * cell_width)
    y1 = round((cell[1] + 1) * cell_height)
    for offset in range(width):
        draw.rectangle([(x0 + offset, y0 + offset), (x1 - offset, y1 - offset)], outline=color)


if __name__ == "__main__":
    main()
