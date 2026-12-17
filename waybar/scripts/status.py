"""Read Linux sysfs without hard-coded hwmon/card indices."""
import json
import os
from pathlib import Path
import socket
import sys

SYS = Path(os.environ.get("WAYBAR_SYSFS", "/sys"))
HOST = os.environ.get("WAYBAR_HOST", socket.gethostname().split(".")[0])

def read(p):
    try: return p.read_text().strip()
    except OSError: return ""

def number(p):
    try: return int(read(p))
    except ValueError: return None

def hwmons():
    return sorted((SYS / "class/hwmon").glob("hwmon*"))

def temperature(hw, labels):
    paths = sorted(hw.glob("temp*_input"))
    for label in labels:
        for p in paths:
            if read(p.with_name(p.name.replace("_input", "_label"))).lower() == label:
                val = number(p)
                if val is not None: return val / 1000
    for p in paths:
        val = number(p)
        if val is not None: return val / 1000
    return None

def cpu():
    for driver in ("k10temp", "zenpower", "coretemp", "cpu_thermal"):
        for h in hwmons():
            if read(h / "name") == driver:
                t = temperature(h, ("tdie", "tctl", "package id 0", "cpu"))
                if t is not None: return t, driver
    return None, "No CPU hwmon sensor found"

def gpu():
    # PC's RX 9070 XT is at 03:00.0; card numbering may change on boot.
    preferred = SYS / "bus/pci/devices/0000:03:00.0"
    if HOST == "nixosPC" and read(preferred / "vendor") == "0x1002" and read(preferred / "class").startswith("0x03"):
        return preferred
    devices = []
    for card in sorted((SYS / "class/drm").glob("card*")):
        if not card.name[4:].isdigit(): continue
        d = card / "device"
        if read(d / "vendor") == "0x1002":
            devices.append(d)
    if not devices: return None
    # Dedicated AMD cards generally report VRAM; prefer the largest.
    return max(devices, key=lambda d: number(d / "mem_info_vram_total") or 0)

def backlight():
    dirs = sorted((SYS / "class/backlight").glob("*"))
    return next((p for p in dirs if p.name == "amdgpu_bl1"), dirs[0] if dirs else None)

def fmt_temp(t, name, icon):
    if t is None: return {"text": f"{icon} --", "tooltip": name, "class": "unavailable"}
    return {"text": f"{icon} {t:.0f}°", "tooltip": f"{name}: {t:.1f} °C", "class": "critical" if t >= 90 else "normal"}

def status(mode):
    if mode == "battery":
        batteries = []
        for b in sorted((SYS / "class/power_supply").glob("*")):
            if read(b / "type") != "Battery" or read(b / "scope") == "Device":
                continue
            if read(b / "present") == "0":
                continue
            cap = number(b / "capacity")
            if cap is not None:
                batteries.append((b, max(0, min(100, cap)), read(b / "status")))
        if not batteries:
            return {"text": ""}
        vals = [cap for b, cap, state in batteries]
        cap = round(sum(vals) / len(vals))
        states = [state for b, val, state in batteries]
        charging = "Charging" in states
        icon = "󰂄" if charging else "󰁺󰁻󰁼󰁽󰁾󰁿󰂀󰂁󰂂󰁹"[min(9, cap // 10)]
        cls = "charging" if charging else "critical" if cap <= 15 else "warning" if cap <= 30 else "normal"
        details = "\n".join(f"{b.name}: {val}% ({state or 'Unknown'})" for b, val, state in batteries)
        return {"text": f"{icon} {cap}%", "tooltip": details, "class": cls}
    if mode == "cpu":
        t, name = cpu()
        return fmt_temp(t, name, "")
    if mode in ("gpu-temp", "gpu-usage"):
        d = gpu()
        if mode == "gpu-usage":
            busy = number(d / "gpu_busy_percent") if d else None
            return {"text": f"󰾲 {busy}%" if busy is not None else "󰾲 --", "tooltip": "AMD GPU usage" if busy is not None else "GPU usage sensor unavailable"}
        if d:
            for h in sorted((d / "hwmon").glob("hwmon*")):
                t = temperature(h, ("edge", "junction"))
                if t is not None: return fmt_temp(t, f"AMD GPU ({d.resolve().name})", "󰢮")
        return fmt_temp(None, "GPU temperature sensor unavailable", "󰢮")
    if mode == "display":
        p = backlight()
        if p:
            val = number(p / "brightness")
            maxval = number(p / "max_brightness")
            if val is not None and maxval:
                percent = max(0, min(100, round(val * 100 / maxval)))
                return {"text": f"󰍹 {percent}%", "tooltip": f"{p.name}: {percent}%\nClick for brightness; scroll to adjust"}
        return {"text": "󰍹", "tooltip": "Display information (fixed brightness)"}
    raise ValueError(mode)

if __name__ == "__main__":
    if sys.argv[1:] == ["backlight-device"]:
        p = backlight()
        if p: print(p.name)
        sys.exit(0 if p else 1)
    print(json.dumps(status(sys.argv[1]), ensure_ascii=False))
