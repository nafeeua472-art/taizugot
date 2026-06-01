import argparse
import base64
import os
import subprocess
from pathlib import Path

import numpy as np
import soundfile as sf
from openai import OpenAI


CLIPS = [
    {
        "filename": "zhu_yuanzhang_crit_01.mp3",
        "prompt": "【角色】男，三十五到四十五岁，中低音偏厚，胸腔共鸣重。是杀出来的头领，不浮，不躁，不讲漂亮话，一开口就像压住全场。\n【场景】刚一刀劈开挡路的人，血气还在冲，后面的弟兄正等他这一句定心。不是演讲，是杀声未散时当场压出来的一句狠话。\n【指导】要狠，但不是乱吼；要沉，要重，要像刀落地。整句短促，语速中快，几乎不停顿。前半句像刀已经砍下去，后半句像把生路硬生生按出来。全程禁止上扬，禁止温柔，禁止笑意，禁止少年感，禁止书卷气。重音死压在“刀”“路”“开”，最后的“了”要像收刀入鞘一样又短又硬。",
        "line": "这一刀下去，路就开了！",
    },
    {
        "filename": "tang_he_crit_01.mp3",
        "prompt": "【角色】男，三十五到四十五岁，中音偏低，嗓子带沙，有粗糙磨出来的火气。是跟主角一起从死人堆里滚出来的老兄弟，开口就是直的，硬的，冲人的。\n【场景】敌人已经贴脸挡路，他是一边撞上去一边吼，不是隔空喊话。对象就是眼前的人，情绪是烦躁、暴怒、嫌对方碍事，像下一刀马上就要砍进肉里。\n【指导】整体必须更狠，更糙，更近身。语速快，起音狠，气口短，像牙关咬着血气往外顶。不要热血少年感，不要豪迈朗诵感，不要任何圆润和温和。重音钉死在“挡路”“滚开”，尤其“滚”要像直接掼出去，句尾砸地，不许飘。",
        "line": "挡路的，给我滚开！",
    },
    {
        "filename": "xu_da_crit_01.mp3",
        "prompt": "【角色】男，三十到四十岁，中低音，线条硬，声音干净但有锋。不是靠喊得大声，而是靠一句话就让人立刻前压的将领。\n【场景】敌阵终于裂口，他比别人更早看到那个机会，也比别人更快下令。这句话不是抒发情绪，是当场把破口吃死的命令。\n【指导】要冷，要利，要像刀尖往前递。整句短、直、快，不拖，不转弯，不抒情。前半句是判断，后半句是压令，语气要像命令已经落地，所有人必须立刻向前。重音压在“开”“前”“压”，尤其“压”字要有往下镇住全军的力量。禁止上扬，禁止轻快得意，禁止少年气。",
        "line": "阵开了，往前压！",
    },
    {
        "filename": "chang_yuchun_crit_01.mp3",
        "prompt": "【角色】男，二十五到三十五岁，年轻，但凶得像压不住的猛兽。胸腔声重，爆发力极强，不文，不雅，动手时就是一股扑上去把人掀碎的狠劲。\n【场景】刀已经抡到眼前，敌人还敢顶，他是贴着对方脸吼出来的。不是示威，是那种真要把人砸烂的杀气，带一点蔑视，带一点兴奋，更多是猛。\n【指导】这一句要最狠，最爆，最像战场上真吼出来。语速快，气息冲，声音往前扑，像整个人连刀带声一起撞出去。不要尖，不要细，不要轻，不要任何温和和节奏美感。前半句像怒问，后半句像直接砸下。重音死压在“挡”“碎”，最后一个“碎”要像把人当场砸裂。",
        "line": "还敢挡？给我碎！",
    },
    {
        "filename": "deng_yu_crit_01.mp3",
        "prompt": "【角色】男，三十五到四十五岁，中低音，老成，稳，可信。不是最张扬的猛将，但是真正能把线顶住的人。\n【场景】局面刚刚稳住，士气还有点悬，他这一句既是在给自己发力，也是给身边弟兄压惊、提气，然后顺势往前推。\n【指导】情绪是沉着发力，不乱吼。语速中等偏快，声音要稳，不能漂。前半句把气口按住，后半句把队伍往前送。重音放在“稳住”“往前压”上，结尾收紧，有压阵感。",
        "line": "稳住这口气，再往前压！",
    },
    {
        "filename": "zhu_wenzheng_crit_01.mp3",
        "prompt": "【角色】男，三十到四十岁，中低音偏硬，性子倔，守城时一口气死死咬住不松。这个人说话不多，但一开口就有硬顶到底的味道。\n【场景】城头正在吃压，他刚把扑上来的敌人砸退半步，这句话不是给敌人听的，是给所有守城的人定心：城没丢，人就不退。\n【指导】短，硬，沉。语速中快，像顶着压力从牙缝里挤出来。不要表演得太大，不要豪迈抒情，重点是死守不退。重音落在“城”“不能退”，最后三个字要一字一字往下压。",
        "line": "城还在，人就不能退！",
    },
    {
        "filename": "li_wenzhong_crit_01.mp3",
        "prompt": "【角色】男，二十五到三十五岁，中音略亮，但一定要是清楚的男声。脑子快，手也快，像擅长机动和侧击的年轻名将。\n【场景】他刚看到敌军侧翼露出破口，机会非常短，所以这句话带着抢时间的兴奋、自信和一点锋利的得意。\n【指导】速度要快，节奏要利索，但不能轻飘成少年。前半句像发现机会时眼睛一亮，后半句像人已经冲出去。重音放在“侧翼开了”“吃进去”，结尾干脆，不拖，不抖。",
        "line": "侧翼开了，我去吃进去！",
    },
    {
        "filename": "mu_ying_crit_01.mp3",
        "prompt": "【角色】男，三十到四十岁，中低音，沉稳，克制，可靠。这个人不是靠大喊大叫压住场面，而是靠一开口就让人觉得阵脚稳了。\n【场景】眼前局面危险，旁边的人已经有点乱，他刚一刀落下稳住局势，这句话是在把周围人的心重新按回去。\n【指导】整体要稳，不急，不躁，不吼。语速中等，每个字都要准。前半句安人心，后半句定局势。不要女声感，不要过亮，不要软。重音放在“别慌”“阵就稳了”，句尾下沉，给人可靠感。",
        "line": "别慌，刀落下去，阵就稳了。",
    },
]


def synthesize_clip(client: OpenAI, prompt: str, line: str) -> np.ndarray:
    raise RuntimeError("internal call requires explicit model and voice configuration")


def synthesize_clip_with_config(
    client: OpenAI,
    model: str,
    voice: str,
    prompt: str,
    line: str,
) -> np.ndarray:
    audio_payload = {"format": "pcm16"}
    if voice:
        audio_payload["voice"] = voice

    completion = client.chat.completions.create(
        model=model,
        messages=[
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": line},
        ],
        audio=audio_payload,
        stream=True,
    )

    collected = []
    total_bytes = 0

    for chunk in completion:
        if not chunk.choices:
            continue
        delta = chunk.choices[0].delta
        audio = getattr(delta, "audio", None)
        if audio is None or "data" not in audio:
            continue
        pcm_bytes = base64.b64decode(audio["data"])
        total_bytes += len(pcm_bytes)
        np_pcm = np.frombuffer(pcm_bytes, dtype=np.int16).astype(np.float32) / 32768.0
        if np_pcm.size > 0:
            collected.append(np_pcm)

    if not collected:
        raise RuntimeError("MiMo 返回中没有音频分片。")

    print(f"received {total_bytes} bytes")
    return np.concatenate(collected)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", default="mimo-v2.5-tts-voicedesign")
    parser.add_argument("--voice", default="")
    parser.add_argument(
        "--output-dir",
        default=r"D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\assets\voices\critical",
    )
    args = parser.parse_args()

    api_key = os.environ.get("MIMO_API_KEY")
    if not api_key:
        raise RuntimeError("缺少 MIMO_API_KEY 环境变量。")

    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    client = OpenAI(api_key=api_key, base_url="https://api.xiaomimimo.com/v1")

    for clip in CLIPS:
        audio = synthesize_clip_with_config(client, args.model, args.voice, clip["prompt"], clip["line"])
        output_path = output_dir / clip["filename"]
        wav_path = output_path.with_suffix(".wav")
        sf.write(wav_path, audio, samplerate=24000)
        subprocess.run(
            [
                "ffmpeg",
                "-y",
                "-loglevel",
                "error",
                "-i",
                str(wav_path),
                str(output_path),
            ],
            check=True,
        )
        wav_path.unlink(missing_ok=True)
        print(f"saved {output_path}")


if __name__ == "__main__":
    main()
