---
name: web-error-boundary-resilience
description: >-
  Use when: Preventing a single failing widget or malformed API record from crashing the entire application into a white screen. Designs fault-tolerant frontend interfaces using granular Error Boundaries, layout-matched loading skeletons, stale-chunk recovery, and deterministic optimistic UI rollbacks. Produces: Tiered Error Boundary components with `resetKeys`, retry actions, and telemetry reporting. | Kích hoạt khi cần: Thiết kế Error Boundaries, Loading Skeletons và Optimistic Rollbacks - Xây dựng giao diện frontend chịu lỗi tốt bằng Error Boundaries phân tầng, loading skeletons khớp bố cục, phục hồi stale-chunk và cơ chế rollback lạc quan tất định..
---

# Graceful UI Error Boundaries, Skeletons, and Optimistic Rollbacks (Thiết kế Error Boundaries, Loading Skeletons và Optimistic Rollbacks)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-error-boundary-resilience`
> **VI Summary:** Xây dựng giao diện frontend chịu lỗi tốt bằng Error Boundaries phân tầng, loading skeletons khớp bố cục, phục hồi stale-chunk và cơ chế rollback lạc quan tất định.

## 1. When to Use / Khi nào kích hoạt
- Preventing a single failing widget or malformed API record from crashing the entire application into a white screen.
- Replacing jarring spinners and layout-shifting loaders with dimension-matched skeletons and delayed loading indicators.
- Handling lazy-loaded JS chunk failures (`ChunkLoadError`) after new production deployments.
- Implementing instant optimistic UI updates (likes, toggles, drag-and-drop) with clean rollback and user notification on failure.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Isolate failure blast radius: place granular Error Boundaries around independent widgets/panels in addition to a top-level route boundary.
- Match skeleton dimensions and layout structure to the loaded content so CLS stays near zero when data arrives.
- Delay showing loading spinners/skeletons briefly (150-250ms) on fast interactions to avoid flicker, while keeping instant optimistic feedback for mutations.
- Every optimistic update must snapshot prior state, revert cleanly on error, and surface an actionable retry toast.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Critical User Flows** | Routes, widgets, and mutations requiring fault isolation, skeletons, or optimistic updates. |
| **Error Telemetry Stack** | Error reporting service (Sentry, Datadog, OpenTelemetry) and PII-scrubbing rules. |
| **Data & Mutation Layer** | TanStack Query, React 19 `useOptimistic`, Server Actions, or custom fetch layer. |
| **Recovery UX Standards** | Retry button behavior, offline/degraded banners, and stale-deployment reload prompts. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Reload Loop Guard: when auto-reloading on `ChunkLoadError`, store a timestamp in `sessionStorage` and allow at most 1 automatic reload per 30 seconds.
- Blast Radius Rule: a secondary sidebar, chart, or recommendation widget must never take down the primary page shell on render error.
- Optimistic Rollback Rule: optimistic mutations must disable conflicting duplicate submits or serialize per-entity updates to avoid out-of-order rollback corruption.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Expecting React Error Boundaries to catch errors inside `onClick` handlers or `setTimeout` callbacks without explicitly forwarding them.
- [!] Triggering an infinite reload loop when a CDN outage returns 404 for a lazy chunk.
- [!] Building skeletons with arbitrary fixed 20px heights that shift the entire page downward when 120px cards load.

### Verification Checklist
- [ ] Tiered Error Boundary components with `resetKeys`, retry actions, and telemetry reporting.
- [ ] Guarded `ChunkLoadError` recovery handler.
- [ ] Dimension-matched skeleton components with zero CLS jump.
- [ ] Tested optimistic mutation rollback with accessible error/retry toast.
