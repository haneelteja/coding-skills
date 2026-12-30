<#
.SYNOPSIS
  Scaffold a new skill in this repo and link it into ~/.claude/skills.

.EXAMPLE
  pwsh -File scripts/new-skill.ps1 -Name stripe-webhooks -Description "Covers X. Use when Y."
  pwsh -File scripts/new-skill.ps1 -Name big-tool -WithReferences -WithScripts
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Name,
    [string]$Description,
    [switch]$WithReferences,
    [switch]$WithScripts,
    [switch]$NoSync
)

$ErrorActionPreference = 'Stop'

# Agent Skills spec: 1-64 chars, a-z/0-9/hyphen, no leading, trailing or doubled hyphen.
if ($Name -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
    throw "Name must be kebab-case (lowercase letters, digits, single hyphens): got '$Name'"
}
if ($Name.Length -gt 64) {
    throw "Name is $($Name.Length) chars; the spec caps it at 64"
}

$root  = Split-Path -Parent $PSScriptRoot
$dir   = Join-Path $root "skills/$Name"
$skill = Join-Path $dir 'SKILL.md'

if (Test-Path $skill) { throw "$skill already exists - edit it instead" }
New-Item -ItemType Directory -Path $dir -Force | Out-Null
if ($WithReferences) { New-Item -ItemType Directory -Path (Join-Path $dir 'references') -Force | Out-Null }
if ($WithScripts)    { New-Item -ItemType Directory -Path (Join-Path $dir 'scripts')    -Force | Out-Null }

if (-not $Description) {
    $Description = "TODO: what this covers, then the conditions that should trigger it. Use when ..."
}
if ($Description.Length -gt 1024) {
    throw "Description is $($Description.Length) chars; the spec caps it at 1024"
}

@"
---
name: $Name
description: $Description
---

# $Name

TODO: one or two lines on what this is and the question it answers.

## Source

TODO: where this came from, and the exact version or revision it describes.

## TODO: the decision-changing content

Only what a future session would otherwise get wrong. Cut anything true of programming
generally. Say why, not just what.
"@ | Set-Content -Path $skill -Encoding utf8

Write-Host "Created $skill" -ForegroundColor Green

if (-not $NoSync) {
    & pwsh -File (Join-Path $PSScriptRoot 'sync-skills.ps1')
}
