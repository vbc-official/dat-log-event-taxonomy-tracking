<#
.SYNOPSIS
PowerShell runner for standalone skill repository dat-log-event-taxonomy-tracking.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/dat-log-event-taxonomy-tracking'
)

$ErrorActionPreference = 'Stop'
$SkillId = '220'
$SkillSlug = 'dat-log-event-taxonomy-tracking'
$RepoUrl = 'https://github.com/vbc-official/dat-log-event-taxonomy-tracking.git'

$RequiredInputs = @(
    @{ Field = 'Product Surface & Journeys'; Detail = 'Core user flows (acquisition, onboarding, core action, billing) across Web/iOS/Android.' },
    @{ Field = 'Analytics Platform'; Detail = 'Target destination (PostHog, Amplitude, Mixpanel, Segment, BigQuery).' },
    @{ Field = 'Key Questions'; Detail = 'Funnels, retention metrics, and feature adoption KPIs the tracking must answer.' },
    @{ Field = 'Privacy/PII Constraints'; Detail = 'GDPR/CCPA rules and prohibited fields (emails, raw tokens, credit cards).' }
)
$Checklist = @(
    'Structured Tracking Plan table (Event Name, Trigger, Source [Client/Server], Properties, Types, Required).',
    'Global context properties and user identity resolution specification.',
    'PII redaction and governance rules.',
    'Engineering QA verification checklist for staging tests.'
)

$WorkflowSteps = @(
    @{ Step = 'Establish Naming and Formatting Standards'; Actions = @('Lock casing (snake_case), tense (past tense: object_actioned), and global context properties (platform, app_version, session_id).', 'Define identity resolution rules: anonymous_id -> user_id alias/identify timing on login and signup.') },
    @{ Step = 'Map Core User Flows to Events'; Actions = @('List the minimum viable set of events covering Acquisition, Activation, Engagement, Monetization, and Retention.', 'Avoid redundant page-view/click clutter; track meaningful intent and server-verified state changes (e.g., order_completed from backend).') },
    @{ Step = 'Specify Typed Event Properties'; Actions = @('Define each property''s name, data type (string, integer, float, boolean, iso_datetime), allowed enum values, and example.', 'Separate event-level properties (plan_id, amount) from user-level traits (account_tier, signup_date).') },
    @{ Step = 'Add Governance and QA Checks'; Actions = @('Flag PII-sensitive fields to hash, redact, or exclude at the SDK/gateway level.', 'Create a pre-release QA checklist for engineering to verify events fire once with valid property types.') },
    @{ Step = 'Version and Publish Schema Documentation'; Actions = @('Assign semantic version tags to the tracking plan and document deprecated events with sunset dates.', 'Generate sample JSON payloads for each core event to serve as automated contract tests.') }
)
$Rules = @(
    'Naming Pattern: <object>_<past_tense_verb> in lowercase snake_case (e.g., subscription_upgraded, report_exported).',
    'Source-of-Truth Rule: financial and billing events MUST be emitted server-side (not client-side) to avoid ad-blocker loss.',
    'Property Cardinality Guard: avoid putting dynamic IDs or free text inside event names.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Designing Clean Product Analytics Event Taxonomies and Schemas'
            Category = 'Data Analytics & Spreadsheets'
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
