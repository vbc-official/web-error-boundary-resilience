#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
