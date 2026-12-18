<#
.SYNOPSIS
PowerShell runner for standalone skill repository web-error-boundary-resilience.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/web-error-boundary-resilience'
)

$ErrorActionPreference = 'Stop'
$SkillId = '025'
$SkillSlug = 'web-error-boundary-resilience'
$RepoUrl = 'https://github.com/vbc-official/web-error-boundary-resilience.git'

$RequiredInputs = @(
    @{ Field = 'Critical User Flows'; Detail = 'Routes, widgets, and mutations requiring fault isolation, skeletons, or optimistic updates.' },
    @{ Field = 'Error Telemetry Stack'; Detail = 'Error reporting service (Sentry, Datadog, OpenTelemetry) and PII-scrubbing rules.' },
    @{ Field = 'Data & Mutation Layer'; Detail = 'TanStack Query, React 19 `useOptimistic`, Server Actions, or custom fetch layer.' },
    @{ Field = 'Recovery UX Standards'; Detail = 'Retry button behavior, offline/degraded banners, and stale-deployment reload prompts.' }
)
$Checklist = @(
    'Tiered Error Boundary components with `resetKeys`, retry actions, and telemetry reporting.',
    'Guarded `ChunkLoadError` recovery handler.',
    'Dimension-matched skeleton components with zero CLS jump.',
    'Tested optimistic mutation rollback with accessible error/retry toast.'
)

$WorkflowSteps = @(
    @{ Step = 'Tier Error Boundaries by Blast Radius'; Actions = @('Wrap top-level routes (`error.tsx` / `react-error-boundary`) and independent dashboard widgets in separate Error Boundaries with contextual fallback cards.', 'Wire `resetKeys` (e.g., route params or query keys) and `onReset` callbacks so clicking ''Try Again'' refetches failed queries and clears error state.') },
    @{ Step = 'Handle Async Errors and Stale Deployment Chunks'; Actions = @('Bridge async/event-handler errors or API 5xx failures into boundary-compatible error states (Error Boundaries only catch render/lifecycle errors).', 'Detect `ChunkLoadError` / dynamic import failures and offer a guarded one-time page reload (using a `sessionStorage` loop guard) to fetch fresh assets.') },
    @{ Step = 'Build CLS-Safe Skeletons and Delayed Loaders'; Actions = @('Author skeleton placeholders matching the exact height, aspect ratio, and grid tracks of loaded cards/rows.', 'Use CSS animation-delay or a 150-200ms threshold before revealing full-panel spinners on fast navigations.') },
    @{ Step = 'Implement Deterministic Optimistic Rollbacks'; Actions = @('Snapshot previous cache/state before applying optimistic changes, cancel conflicting in-flight reads, and restore the exact snapshot on mutation error.', 'Display a non-blocking `role=''status''` / `aria-live=''polite''` error toast with a Retry action when rollback occurs.') },
    @{ Step = 'Verify Chaos, Error Reporting, and Recovery'; Actions = @('Test forced component throws, 500 API responses, and blocked JS chunk requests to confirm graceful fallback UI and zero white screens.', 'Verify error telemetry captures component stack + scrubbed context without leaking tokens or PII.') }
)
$Rules = @(
    'Reload Loop Guard: when auto-reloading on `ChunkLoadError`, store a timestamp in `sessionStorage` and allow at most 1 automatic reload per 30 seconds.',
    'Blast Radius Rule: a secondary sidebar, chart, or recommendation widget must never take down the primary page shell on render error.',
    'Optimistic Rollback Rule: optimistic mutations must disable conflicting duplicate submits or serialize per-entity updates to avoid out-of-order rollback corruption.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Graceful UI Error Boundaries, Skeletons, and Optimistic Rollbacks'
            Category = 'Frontend & Web Engineering'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
