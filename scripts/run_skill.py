#!/usr/bin/env python3
"""Python runner and input validator for web-error-boundary-resilience."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "025",
  "slug": "web-error-boundary-resilience",
  "title": "Graceful UI Error Boundaries, Skeletons, and Optimistic Rollbacks",
  "description": "Designs fault-tolerant frontend interfaces using granular Error Boundaries, layout-matched loading skeletons, stale-chunk recovery, and deterministic optimistic UI rollbacks.",
  "category": "Frontend & Web Engineering",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Critical User Flows",
      "detail": "Routes, widgets, and mutations requiring fault isolation, skeletons, or optimistic updates."
    },
    {
      "field": "Error Telemetry Stack",
      "detail": "Error reporting service (Sentry, Datadog, OpenTelemetry) and PII-scrubbing rules."
    },
    {
      "field": "Data & Mutation Layer",
      "detail": "TanStack Query, React 19 `useOptimistic`, Server Actions, or custom fetch layer."
    },
    {
      "field": "Recovery UX Standards",
      "detail": "Retry button behavior, offline/degraded banners, and stale-deployment reload prompts."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Tier Error Boundaries by Blast Radius",
      "actions": [
        "Wrap top-level routes (`error.tsx` / `react-error-boundary`) and independent dashboard widgets in separate Error Boundaries with contextual fallback cards.",
        "Wire `resetKeys` (e.g., route params or query keys) and `onReset` callbacks so clicking 'Try Again' refetches failed queries and clears error state."
      ]
    },
    {
      "stepTitle": "Handle Async Errors and Stale Deployment Chunks",
      "actions": [
        "Bridge async/event-handler errors or API 5xx failures into boundary-compatible error states (Error Boundaries only catch render/lifecycle errors).",
        "Detect `ChunkLoadError` / dynamic import failures and offer a guarded one-time page reload (using a `sessionStorage` loop guard) to fetch fresh assets."
      ]
    },
    {
      "stepTitle": "Build CLS-Safe Skeletons and Delayed Loaders",
      "actions": [
        "Author skeleton placeholders matching the exact height, aspect ratio, and grid tracks of loaded cards/rows.",
        "Use CSS animation-delay or a 150-200ms threshold before revealing full-panel spinners on fast navigations."
      ]
    },
    {
      "stepTitle": "Implement Deterministic Optimistic Rollbacks",
      "actions": [
        "Snapshot previous cache/state before applying optimistic changes, cancel conflicting in-flight reads, and restore the exact snapshot on mutation error.",
        "Display a non-blocking `role='status'` / `aria-live='polite'` error toast with a Retry action when rollback occurs."
      ]
    },
    {
      "stepTitle": "Verify Chaos, Error Reporting, and Recovery",
      "actions": [
        "Test forced component throws, 500 API responses, and blocked JS chunk requests to confirm graceful fallback UI and zero white screens.",
        "Verify error telemetry captures component stack + scrubbed context without leaking tokens or PII."
      ]
    }
  ],
  "rules": [
    "Reload Loop Guard: when auto-reloading on `ChunkLoadError`, store a timestamp in `sessionStorage` and allow at most 1 automatic reload per 30 seconds.",
    "Blast Radius Rule: a secondary sidebar, chart, or recommendation widget must never take down the primary page shell on render error.",
    "Optimistic Rollback Rule: optimistic mutations must disable conflicting duplicate submits or serialize per-entity updates to avoid out-of-order rollback corruption."
  ],
  "pitfalls": [
    "Expecting React Error Boundaries to catch errors inside `onClick` handlers or `setTimeout` callbacks without explicitly forwarding them.",
    "Triggering an infinite reload loop when a CDN outage returns 404 for a lazy chunk.",
    "Building skeletons with arbitrary fixed 20px heights that shift the entire page downward when 120px cards load."
  ],
  "checklist": [
    "Tiered Error Boundary components with `resetKeys`, retry actions, and telemetry reporting.",
    "Guarded `ChunkLoadError` recovery handler.",
    "Dimension-matched skeleton components with zero CLS jump.",
    "Tested optimistic mutation rollback with accessible error/retry toast."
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
