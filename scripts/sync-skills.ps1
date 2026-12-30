<#
.SYNOPSIS
  Links every skill in this repo's skills/ directory into ~/.claude/skills/ so it loads in
  every Claude Code session.

.DESCRIPTION
  Each skills/<name>/ becomes a symlink at ~/.claude/skills/<name> pointing back here, so
  this repo stays the single source of truth: edit a SKILL.md and every session picks the
  change up on its next start. No copies to drift.

  Symlinks on Windows need either Developer Mode (Settings > System > For developers) or an
  elevated shell. If creation fails, the script says so and falls back to nothing - it will
  not silently leave you a copy that drifts.

.PARAMETER Prune
  Also remove links in ~/.claude/skills/ that point into this repo but no longer have a
  matching source directory.

.EXAMPLE
  pwsh -File scripts/sync-skills.ps1
  pwsh -File scripts/sync-skills.ps1 -Prune
#>
[CmdletBinding()]
param([switch]$Prune)

$ErrorActionPreference = 'Stop'

$repoSkills = Join-Path (Split-Path -Parent $PSScriptRoot) 'skills'
$target     = Join-Path $HOME '.claude/skills'

if (-not (Test-Path $repoSkills)) { throw "No skills directory at $repoSkills" }
if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target | Out-Null }

$linked = 0; $skipped = 0; $failed = 0

foreach ($skill in Get-ChildItem -Path $repoSkills -Directory) {
    $manifest = Join-Path $skill.FullName 'SKILL.md'
    if (-not (Test-Path $manifest)) {
        Write-Host "skip   $($skill.Name) - no SKILL.md" -ForegroundColor DarkYellow
        $skipped++; continue
    }

    $link = Join-Path $target $skill.Name
    $existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue

    if ($existing) {
        if ($existing.LinkType -eq 'SymbolicLink' -and $existing.Target -contains $skill.FullName) {
            Write-Host "ok     $($skill.Name)" -ForegroundColor DarkGray
            $skipped++; continue
        }
        if ($existing.LinkType -ne 'SymbolicLink') {
            # A real directory with the same name is someone's work, not ours to delete.
            Write-Host "SKIP   $($skill.Name) - a real directory already exists at $link; move or rename it first" -ForegroundColor Red
            $failed++; continue
        }
        Remove-Item -LiteralPath $link -Force   # stale link, repoint it
    }

    try {
        New-Item -ItemType SymbolicLink -Path $link -Target $skill.FullName -ErrorAction Stop | Out-Null
        Write-Host "link   $($skill.Name)" -ForegroundColor Green
        $linked++
    } catch {
        Write-Host "FAIL   $($skill.Name) - $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "       Enable Developer Mode or run this script from an elevated shell." -ForegroundColor Red
        $failed++
    }
}

if ($Prune) {
    foreach ($item in Get-ChildItem -Path $target -Force) {
        if ($item.LinkType -ne 'SymbolicLink') { continue }
        $t = @($item.Target)[0]
        if ($t -and $t.StartsWith($repoSkills, [StringComparison]::OrdinalIgnoreCase) -and -not (Test-Path $t)) {
            Remove-Item -LiteralPath $item.FullName -Force
            Write-Host "prune  $($item.Name)" -ForegroundColor Yellow
        }
    }
}

Write-Host ""
Write-Host "$linked linked, $skipped unchanged, $failed failed. Restart Claude Code to pick up changes."
if ($failed -gt 0) { exit 1 }
