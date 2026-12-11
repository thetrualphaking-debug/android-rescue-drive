"""
Android Rescue Drive
Recovery Integration Engine

Combines device diagnostics, recovery assessment,
and backup verification into one safe report.

This engine does not unlock, reset, flash, or erase devices.
"""
import sys
from pathlib import Path

sys.path.insert(
    0,
    str(Path(__file__).resolve().parents[2])
)

from src.diagnostics.recovery_assessment import assess_device
from src.diagnostics.backup_verification import verify_backup



def build_recovery_report(device_report, backup_report):
    assessment = assess_device(device_report)
    backup = verify_backup(backup_report)

    warnings = []
    warnings.extend(assessment.get("warnings", []))
    warnings.extend(backup.get("warnings", []))

    recommended_actions = list(
        assessment.get("recommended_actions", [])
    )

    if backup["backup_status"] != "VERIFIED":
        recommended_actions.append(
            "Do not consider a factory reset until a complete "
            "backup is independently verified."
        )

    return {
        "device_assessment": assessment,
        "backup_assessment": backup,
        "overall_risk_level": (
            "HIGH"
            if (
                assessment["risk_level"] == "HIGH"
                or backup["risk_level"] == "HIGH"
            )
            else "MODERATE"
            if (
                assessment["risk_level"] == "MODERATE"
                or backup["risk_level"] == "MODERATE"
            )
            else "LOW"
        ),
        "recommended_actions": recommended_actions,
        "warnings": warnings,
        "data_erasure_performed": False,
        "destructive_operations_allowed": False,
        "user_data_protection_priority": True
    }


if __name__ == "__main__":
    import json

    sample_device = {
        "device_status": "CONNECTED",
        "warnings": [],
        "safety": {
            "data_erasure_performed": False
        }
    }

    sample_backup = {
        "exists": False
    }

    print(json.dumps(
        build_recovery_report(sample_device, sample_backup),
        indent=2
    ))
  
