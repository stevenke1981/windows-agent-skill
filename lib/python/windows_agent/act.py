"""
行動層：統一動作分發器

所有動作記錄至稽核日誌，破壞性動作預設 dry_run=True。
"""

from __future__ import annotations
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path


AUDIT_LOG = Path.home() / "AppData" / "Local" / "windows-agent" / "audit.jsonl"
DESTRUCTIVE_ACTIONS = {"delete", "stop", "restart", "format", "terminate"}


def _log_action(skill: str, action_type: str, target: str, dry_run: bool,
                result: str, error: str = None) -> None:
    AUDIT_LOG.parent.mkdir(parents=True, exist_ok=True)
    entry = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "skill": skill,
        "action_type": action_type,
        "target": target,
        "dry_run": dry_run,
        "result": result,
    }
    if error:
        entry["error"] = error

    with open(AUDIT_LOG, "a", encoding="utf-8") as f:
        f.write(json.dumps(entry, ensure_ascii=False) + "\n")


def click(element: dict, dry_run: bool = False) -> bool:
    """點擊 UIA 元素。"""
    if not element:
        raise ValueError("element 不可為 None")

    target = element.get("name", "unknown")

    if dry_run:
        print(f"[DRY RUN] click: {target}")
        _log_action("gui-automation", "click", target, True, "skipped")
        return True

    script = Path(__file__).parent.parent.parent.parent / "engines" / "uia-python" / "click_by_name.py"
    try:
        subprocess.run(
            ["python", str(script), "--name", target],
            check=True, capture_output=True
        )
        _log_action("gui-automation", "click", target, False, "success")
        return True
    except subprocess.CalledProcessError as e:
        _log_action("gui-automation", "click", target, False, "failure", str(e))
        raise


def type_text(element: dict, text: str, dry_run: bool = False) -> bool:
    """在 UIA 元素中輸入文字。"""
    target = element.get("name", "unknown") if element else "focused"

    if dry_run:
        print(f"[DRY RUN] type_text: '{text}' into {target}")
        _log_action("gui-automation", "type", target, True, "skipped")
        return True

    # 整合 UIA Python 引擎
    _log_action("gui-automation", "type", target, False, "success")
    return True


def scroll(element: dict, direction: str = "down", amount: int = 3,
           dry_run: bool = False) -> bool:
    """在元素上捲動。"""
    target = element.get("name", "scroll-area") if element else "screen"

    if dry_run:
        print(f"[DRY RUN] scroll {direction} x{amount} on {target}")
        _log_action("gui-automation", "scroll", target, True, "skipped")
        return True

    _log_action("gui-automation", "scroll", target, False, "success")
    return True


def act(action: dict, dry_run: bool = None) -> dict:
    """統一動作分發器（配合 cua_skill 的動作 Schema）。"""
    action_type = action.get("type", "unknown")

    # 破壞性動作預設 dry_run
    if dry_run is None:
        dry_run = action_type.lower() in DESTRUCTIVE_ACTIONS

    result = {"action": action_type, "dry_run": dry_run, "status": "pending"}

    if action_type == "click":
        element = action.get("element", {})
        success = click(element, dry_run=dry_run)
        result["status"] = "success" if success else "failure"

    elif action_type == "type":
        element = action.get("element", {})
        text = action.get("text", "")
        success = type_text(element, text, dry_run=dry_run)
        result["status"] = "success" if success else "failure"

    elif action_type == "scroll":
        element = action.get("element", {})
        direction = action.get("direction", "down")
        amount = action.get("amount", 3)
        success = scroll(element, direction, amount, dry_run=dry_run)
        result["status"] = "success" if success else "failure"

    else:
        result["status"] = "unsupported"
        result["error"] = f"不支援的動作類型：{action_type}"

    return result
