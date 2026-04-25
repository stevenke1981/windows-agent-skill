"""
感知層：截圖 + UIA 元素樹快照

整合 Windows-Use (UIA) 和 cua_skill (截圖推理) 的感知能力。
"""

from __future__ import annotations
import json
import subprocess
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path


@dataclass
class WindowState:
    timestamp: str
    screenshot_path: str
    uia_tree: dict
    focused_element: dict | None = None


def capture_screenshot(output_dir: str = None) -> str:
    """截圖並儲存，回傳檔案路徑。"""
    if output_dir is None:
        output_dir = Path.home() / "AppData" / "Local" / "windows-agent" / "screenshots"

    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    output_path = output_dir / f"screenshot_{timestamp}.png"

    # 使用 engines/uia-python 的截圖功能
    script = Path(__file__).parent.parent.parent.parent / "engines" / "uia-python" / "capture.py"
    if script.exists():
        subprocess.run(["python", str(script), "--output", str(output_path)], check=True)

    return str(output_path)


def get_uia_tree(window_title: str = None) -> dict:
    """取得 UIA 元素樹，可選擇特定視窗。"""
    script = Path(__file__).parent.parent.parent.parent / "engines" / "uia-python" / "inspect_tree.py"

    args = ["python", str(script), "--format", "json"]
    if window_title:
        args += ["--window", window_title]

    if script.exists():
        result = subprocess.run(args, capture_output=True, text=True, check=True)
        return json.loads(result.stdout)

    return {}


def find_element(name: str = None, control_type: str = None, window_title: str = None) -> dict | None:
    """在 UIA 樹中找到符合條件的元素。"""
    tree = get_uia_tree(window_title)
    return _search_tree(tree, name=name, control_type=control_type)


def _search_tree(node: dict, name: str = None, control_type: str = None) -> dict | None:
    if not node:
        return None

    match = True
    if name and node.get("name") != name:
        match = False
    if control_type and node.get("control_type") != control_type:
        match = False

    if match and (name or control_type):
        return node

    for child in node.get("children", []):
        result = _search_tree(child, name=name, control_type=control_type)
        if result:
            return result

    return None


def perceive(window_title: str = None) -> WindowState:
    """取得目前視窗狀態（截圖 + UIA 樹）。"""
    screenshot = capture_screenshot()
    tree = get_uia_tree(window_title)

    return WindowState(
        timestamp=datetime.now().isoformat(),
        screenshot_path=screenshot,
        uia_tree=tree,
    )
