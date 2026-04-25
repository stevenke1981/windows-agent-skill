"""
安全層：允許清單、確認閘道、路徑驗證
"""

from __future__ import annotations
import os
from pathlib import Path


SAFE_BASE_PATHS = [
    Path.home(),
    Path(os.environ.get("TEMP", "C:/Windows/Temp")),
    Path("D:/windows"),
]

BLOCKED_PATHS = [
    Path("C:/Windows/System32"),
    Path("C:/Windows/SysWOW64"),
    Path("C:/Program Files"),
]


def is_path_safe(path: str | Path) -> bool:
    """檢查路徑是否在允許的安全範圍內。"""
    p = Path(path).resolve()

    for blocked in BLOCKED_PATHS:
        try:
            p.relative_to(blocked.resolve())
            return False  # 在禁止路徑內
        except ValueError:
            pass

    for safe in SAFE_BASE_PATHS:
        try:
            p.relative_to(safe.resolve())
            return True  # 在安全路徑內
        except ValueError:
            pass

    return False  # 不在任何已知安全路徑內


def confirm_destructive(action: str, target: str) -> bool:
    """要求使用者確認破壞性操作。"""
    print(f"\n[安全確認] 即將執行破壞性操作：")
    print(f"  動作：{action}")
    print(f"  目標：{target}")
    answer = input("確認執行？(y/N): ").strip().lower()
    return answer == "y"


def validate_action(action_type: str, target: str, dry_run: bool) -> tuple[bool, str]:
    """
    驗證動作是否允許執行。
    回傳 (allowed, reason)。
    """
    if action_type.lower() in {"delete", "format", "terminate"}:
        if not is_path_safe(target):
            return False, f"目標路徑不在安全範圍內：{target}"

        if not dry_run:
            allowed = confirm_destructive(action_type, target)
            if not allowed:
                return False, "使用者取消操作"

    return True, "ok"
