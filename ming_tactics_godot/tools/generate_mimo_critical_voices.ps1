param(
    [string]$OutputDir = "D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\assets\voices\critical"
)

$ErrorActionPreference = "Stop"

python "D:\mingtaizu\ming_tactics_prototype_2026-05-18_06-41-02(1)\ming_tactics_godot\tools\generate_mimo_critical_voices.py" --output-dir $OutputDir
