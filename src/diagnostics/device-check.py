
#!/usr/bin/env python3
"""
Android Rescue Drive
Read-only Android device diagnostics.

No factory resets, formatting, flashing, or data deletion.
"""

import json
import shutil
import subprocess
import sys


def run_command(command, timeout=10):
    try:
        result = subprocess.run(
            command,
            capture_output=True,
            text=True,
            timeout=timeout,
            check=False
        )
        if result.returncode == 0:
            return result.stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        pass

    return None


def get_property(serial, prop):
    return run_command([
        "adb", "-s", serial, "shell",
        "getprop", prop
    ])


def diagnose():
    report = {
        "tool": "Android Rescue Drive",
        "diagnostic_mode": "READ_ONLY",
        "adb_available": False,
        "device_connected": False,
        "device_status": "UNKNOWN",
        "device": {},
        "warnings": [],
        "safety": {
            "data_erasure_performed": False,
            "destructive_operations_enabled": False
        }
    }

    if not shutil.which("adb"):
        report["warnings"].append(
            "ADB is not installed or not available."
        )
        return report

    report["adb_available"] = True

    devices = run_command(["adb", "devices"])

    if devices is None:
        report["warnings"].append(
            "Unable to communicate with ADB."
        )
        return report

    connected = []

    for line in devices.splitlines()[1:]:
        parts = line.split()
        if len(parts) >= 2:
            connected.append((parts[0], parts[1]))

    authorized = [
        serial for serial, status in connected
        if status == "device"
    ]

    if not authorized:
        if any(status == "unauthorized"
               for _, status in connected):
            report["device_status"] = "UNAUTHORIZED"
            report["warnings"].append(
                "Device authorization is required."
            )
        elif any(status == "offline"
                 for _, status in connected):
            report["device_status"] = "OFFLINE"
            report["warnings"].append(
                "ADB reports an offline device."
            )
        else:
            report["warnings"].append(
                "No authorized Android device detected."
            )
        return report

    if len(authorized) > 1:
        report["device_status"] = "MULTIPLE_DEVICES"
        report["warnings"].append(
            "Multiple devices detected. Connect one device at a time."
        )
        return report

    serial = authorized[0]
    report["device_connected"] = True
    report["device_status"] = "CONNECTED"

    properties = {
        "manufacturer": "ro.product.manufacturer",
        "model": "ro.product.model",
        "android_version": "ro.build.version.release",
        "build_number": "ro.build.display.id",
        "security_patch": "ro.build.version.security_patch"
    }

    for key, prop in properties.items():
        value = get_property(serial, prop)
        report["device"][key] = value or "UNKNOWN"

    battery = run_command([
        "adb", "-s", serial,
        "shell", "dumpsys", "battery"
    ])

    if battery:
        for line in battery.splitlines():
            if line.strip().startswith("level:"):
                report["device"]["battery_level"] = (
                    line.split(":", 1)[1].strip()
                )
                break

    storage = run_command([
        "adb", "-s", serial,
        "shell", "df", "-h", "/data"
    ])

    if storage:
        report["device"]["storage_check"] = (
            "AVAILABLE"
        )
    else:
        report["device"]["storage_check"] = (
            "UNAVAILABLE"
        )
        report["warnings"].append(
            "Storage information could not be retrieved."
        )

    return report


if __name__ == "__main__":
    result = diagnose()
    print(json.dumps(result, indent=2))

    if not result["adb_available"]:
        sys.exit(1)
