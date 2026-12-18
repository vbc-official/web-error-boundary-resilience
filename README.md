# Graceful UI Error Boundaries, Skeletons, and Optimistic Rollbacks (Thiết kế Error Boundaries, Loading Skeletons và Optimistic Rollbacks)

> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-error-boundary-resilience` | **License:** MIT

- **EN:** Designs fault-tolerant frontend interfaces using granular Error Boundaries, layout-matched loading skeletons, stale-chunk recovery, and deterministic optimistic UI rollbacks.
- **VI:** **Thiết kế Error Boundaries, Loading Skeletons và Optimistic Rollbacks** - Xây dựng giao diện frontend chịu lỗi tốt bằng Error Boundaries phân tầng, loading skeletons khớp bố cục, phục hồi stale-chunk và cơ chế rollback lạc quan tất định.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Graceful UI Error Boundaries, Skeletons, and Optimistic Rollbacks** (**Thiết kế Error Boundaries, Loading Skeletons và Optimistic Rollbacks**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Preventing a single failing widget or malformed API record from crashing the entire application into a white screen.
- Replacing jarring spinners and layout-shifting loaders with dimension-matched skeletons and delayed loading indicators.
- Handling lazy-loaded JS chunk failures (`ChunkLoadError`) after new production deployments.
- Implementing instant optimistic UI updates (likes, toggles, drag-and-drop) with clean rollback and user notification on failure.

**Sample Prompts (EN / VI):**
- *"Use `web-error-boundary-resilience` to execute Graceful UI Error Boundaries, Skeletons, and Optimistic Rollbacks for my current project."*
- *"Áp dụng skill `web-error-boundary-resilience` (Thiết kế Error Boundaries, Loading Skeletons và Optimistic Rollbacks) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Graceful UI Error Boundaries, Skeletons, and Optimistic Rollbacks."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Isolate failure blast radius: place granular Error Boundaries around independent widgets/panels in addition to a top-level route boundary.
- Match skeleton dimensions and layout structure to the loaded content so CLS stays near zero when data arrives.
- Delay showing loading spinners/skeletons briefly (150-250ms) on fast interactions to avoid flicker, while keeping instant optimistic feedback for mutations.
- Every optimistic update must snapshot prior state, revert cleanly on error, and surface an actionable retry toast.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Critical User Flows** | Routes, widgets, and mutations requiring fault isolation, skeletons, or optimistic updates. |
| **Error Telemetry Stack** | Error reporting service (Sentry, Datadog, OpenTelemetry) and PII-scrubbing rules. |
| **Data & Mutation Layer** | TanStack Query, React 19 `useOptimistic`, Server Actions, or custom fetch layer. |
| **Recovery UX Standards** | Retry button behavior, offline/degraded banners, and stale-deployment reload prompts. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Critical User Flows": "<Routes, widgets, and mutations requiring fault i>",
  "Error Telemetry Stack": "<Error reporting service (Sentry, Datadog, OpenTe>",
  "Data & Mutation Layer": "<TanStack Query, React 19 `useOptimistic`, Server>",
  "Recovery UX Standards": "<Retry button behavior, offline/degraded banners,>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Tier Error Boundaries by Blast Radius
  - Wrap top-level routes (`error.tsx` / `react-error-boundary`) and independent dashboard widgets in separate Error Boundaries with contextual fallback cards.
  - Wire `resetKeys` (e.g., route params or query keys) and `onReset` callbacks so clicking 'Try Again' refetches failed queries and clears error state.

### Step 2: Handle Async Errors and Stale Deployment Chunks
  - Bridge async/event-handler errors or API 5xx failures into boundary-compatible error states (Error Boundaries only catch render/lifecycle errors).
  - Detect `ChunkLoadError` / dynamic import failures and offer a guarded one-time page reload (using a `sessionStorage` loop guard) to fetch fresh assets.

### Step 3: Build CLS-Safe Skeletons and Delayed Loaders
  - Author skeleton placeholders matching the exact height, aspect ratio, and grid tracks of loaded cards/rows.
  - Use CSS animation-delay or a 150-200ms threshold before revealing full-panel spinners on fast navigations.

### Step 4: Implement Deterministic Optimistic Rollbacks
  - Snapshot previous cache/state before applying optimistic changes, cancel conflicting in-flight reads, and restore the exact snapshot on mutation error.
  - Display a non-blocking `role='status'` / `aria-live='polite'` error toast with a Retry action when rollback occurs.

### Step 5: Verify Chaos, Error Reporting, and Recovery
  - Test forced component throws, 500 API responses, and blocked JS chunk requests to confirm graceful fallback UI and zero white screens.
  - Verify error telemetry captures component stack + scrubbed context without leaking tokens or PII.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Reload Loop Guard: when auto-reloading on `ChunkLoadError`, store a timestamp in `sessionStorage` and allow at most 1 automatic reload per 30 seconds.
- Blast Radius Rule: a secondary sidebar, chart, or recommendation widget must never take down the primary page shell on render error.
- Optimistic Rollback Rule: optimistic mutations must disable conflicting duplicate submits or serialize per-entity updates to avoid out-of-order rollback corruption.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Expecting React Error Boundaries to catch errors inside `onClick` handlers or `setTimeout` callbacks without explicitly forwarding them.
- [!] Triggering an infinite reload loop when a CDN outage returns 404 for a lazy chunk.
- [!] Building skeletons with arbitrary fixed 20px heights that shift the entire page downward when 120px cards load.

### Verification Checklist
- [ ] Tiered Error Boundary components with `resetKeys`, retry actions, and telemetry reporting.
- [ ] Guarded `ChunkLoadError` recovery handler.
- [ ] Dimension-matched skeleton components with zero CLS jump.
- [ ] Tested optimistic mutation rollback with accessible error/retry toast.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/web-error-boundary-resilience.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\web-error-boundary-resilience` (Windows) or `~/.gemini/config/plugins/web-error-boundary-resilience` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/web-error-boundary-resilience/` into `.agents/skills/web-error-boundary-resilience` or `.claude/skills/web-error-boundary-resilience`.

### Repository Layout / Cấu trúc tệp
```text
web-error-boundary-resilience/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/web-error-boundary-resilience/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
