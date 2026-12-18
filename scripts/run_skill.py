#!/usr/bin/env python3
"""Python runner and input validator for dat-log-event-taxonomy-tracking."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "220",
  "slug": "dat-log-event-taxonomy-tracking",
  "title": "Designing Clean Product Analytics Event Taxonomies and Schemas",
  "description": "Designs consistent, versioned product analytics tracking plans using Object-Action naming conventions, typed event properties, and user/session identity resolution rules.",
  "category": "Data Analytics & Spreadsheets",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Product Surface & Journeys",
      "detail": "Core user flows (acquisition, onboarding, core action, billing) across Web/iOS/Android."
    },
    {
      "field": "Analytics Platform",
      "detail": "Target destination (PostHog, Amplitude, Mixpanel, Segment, BigQuery)."
    },
    {
      "field": "Key Questions",
      "detail": "Funnels, retention metrics, and feature adoption KPIs the tracking must answer."
    },
    {
      "field": "Privacy/PII Constraints",
      "detail": "GDPR/CCPA rules and prohibited fields (emails, raw tokens, credit cards)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Establish Naming and Formatting Standards",
      "actions": [
        "Lock casing (snake_case), tense (past tense: object_actioned), and global context properties (platform, app_version, session_id).",
        "Define identity resolution rules: anonymous_id -> user_id alias/identify timing on login and signup."
      ]
    },
    {
      "stepTitle": "Map Core User Flows to Events",
      "actions": [
        "List the minimum viable set of events covering Acquisition, Activation, Engagement, Monetization, and Retention.",
        "Avoid redundant page-view/click clutter; track meaningful intent and server-verified state changes (e.g., order_completed from backend)."
      ]
    },
    {
      "stepTitle": "Specify Typed Event Properties",
      "actions": [
        "Define each property's name, data type (string, integer, float, boolean, iso_datetime), allowed enum values, and example.",
        "Separate event-level properties (plan_id, amount) from user-level traits (account_tier, signup_date)."
      ]
    },
    {
      "stepTitle": "Add Governance and QA Checks",
      "actions": [
        "Flag PII-sensitive fields to hash, redact, or exclude at the SDK/gateway level.",
        "Create a pre-release QA checklist for engineering to verify events fire once with valid property types."
      ]
    },
    {
      "stepTitle": "Version and Publish Schema Documentation",
      "actions": [
        "Assign semantic version tags to the tracking plan and document deprecated events with sunset dates.",
        "Generate sample JSON payloads for each core event to serve as automated contract tests."
      ]
    }
  ],
  "rules": [
    "Naming Pattern: <object>_<past_tense_verb> in lowercase snake_case (e.g., subscription_upgraded, report_exported).",
    "Source-of-Truth Rule: financial and billing events MUST be emitted server-side (not client-side) to avoid ad-blocker loss.",
    "Property Cardinality Guard: avoid putting dynamic IDs or free text inside event names."
  ],
  "pitfalls": [
    "Creating separate event names for every button color or screen position instead of using properties.",
    "Tracking revenue/purchase events only in frontend JavaScript where ad-blockers drop 15-30% of events.",
    "Logging unhashed email addresses, phone numbers, or tokens inside generic event properties."
  ],
  "checklist": [
    "Structured Tracking Plan table (Event Name, Trigger, Source [Client/Server], Properties, Types, Required).",
    "Global context properties and user identity resolution specification.",
    "PII redaction and governance rules.",
    "Engineering QA verification checklist for staging tests."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
