<#
.SYNOPSIS
  Check every skill in this repo against the Agent Skills spec.

.DESCRIPTION
  Structural rules only, from https://agentskills.io/specification (see
  skills/skill-intake/references/spec.md):
    - name: required, 1-64 chars, ^[a-z0-9]+(-[a-z0-9]+)*$, must match the directory
    - description: required, 1-1024 chars (YAML block scalars are followed and measured)
    - compatibility: 1-500 chars when present
    - only name/description/license/compatibility/metadata/allowed-tools are defined fields
    - version is not a top-level field
    - SKILL.md body under 500 lines (recommendation -> warning, not failure)
    - references one level deep (recommendation -> warning)

  Exits 1 if any skill fails, so it can gate a commit.

.EXAMPLE
  pwsh -File scripts/validate-skills.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

# Reads one frontmatter scalar. A value of '|' or '>' opens a YAML block scalar, whose real
# text sits on the following indented lines - splitting on the first colon alone returns the
# '|' and silently passes a field nothing has checked.
# Returns $null when the key is absent, '' when it is present but empty.
function Get-FrontmatterValue {
    param([string[]]$Lines, [string]$Key)

    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -notmatch "^$([regex]::Escape($Key)):") { continue }

        $value = ($Lines[$i] -split ':', 2)[1].Trim()
        if ($value -match '^[|>][-+]?\d*$') {
            $parts = @()
            for ($j = $i + 1; $j -lt $Lines.Count; $j++) {
                if ($Lines[$j] -match '^\S') { break }      # back to a top-level key
                $parts += $Lines[$j].Trim()
            }
            $value = ($parts -join ' ').Trim()
        }
        return $value
    }
    return $null
}

$root   = Split-Path -Parent $PSScriptRoot
$dir    = Join-Path $root 'skills'
$known  = @('name','description','license','compatibility','metadata','allowed-tools')
$errors = 0; $warnings = 0

foreach ($skill in Get-ChildItem -Path $dir -Directory | Sort-Object Name) {
    $file = Join-Path $skill.FullName 'SKILL.md'
    $fail = [System.Collections.Generic.List[string]]::new()
    $warn = [System.Collections.Generic.List[string]]::new()

    if (-not (Test-Path $file)) {
        Write-Host "FAIL  $($skill.Name) - no SKILL.md" -ForegroundColor Red
        $errors++; continue
    }

    $lines = Get-Content -LiteralPath $file
    if ($lines.Count -eq 0 -or $lines[0].Trim() -ne '---') {
        $fail.Add('does not start with YAML frontmatter')
    } else {
        $end = -1
        for ($i = 1; $i -lt $lines.Count; $i++) { if ($lines[$i].Trim() -eq '---') { $end = $i; break } }
        if ($end -lt 0) { $fail.Add('frontmatter is not closed') }
        else {
            $fm = @($lines[1..($end - 1)])
            $body = $lines.Count - $end - 1

            # Top-level keys only: a nested mapping (metadata:) is indented, so skip indented lines.
            $keys = $fm | Where-Object { $_ -match '^[^\s#][^:]*:' } |
                          ForEach-Object { ($_ -split ':', 2)[0].Trim() }

            # The spec defines six fields and says metadata holds "additional properties not
            # defined by the Agent Skills spec", but it never forbids other top-level keys and
            # never says a validator should reject one. Real skills carry host fields the spec
            # does not list, such as Claude Code's argument-hint, so an unrecognised key is
            # reported and not failed. Checked at agentskills.io/specification, 2026-12-31.
            foreach ($k in $keys) {
                if ($k -notin $known) {
                    if ($k -eq 'version') { $warn.Add("'version' is not a defined field - metadata is where the spec puts extra properties") }
                    else { $warn.Add("frontmatter field '$k' is not defined by the spec (host extension?)") }
                }
            }

            $n      = Get-FrontmatterValue -Lines $fm -Key 'name'
            $d      = Get-FrontmatterValue -Lines $fm -Key 'description'
            $compat = Get-FrontmatterValue -Lines $fm -Key 'compatibility'

            if ($null -eq $n) { $fail.Add('missing required field: name') }
            else {
                if ($n -ne $skill.Name)            { $fail.Add("name '$n' does not match directory '$($skill.Name)'") }
                if ($n.Length -lt 1 -or $n.Length -gt 64) { $fail.Add("name is $($n.Length) chars (spec: 1-64)") }
                if ($n -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { $fail.Add("name '$n' breaks the charset rule (a-z 0-9, single hyphens)") }
            }

            if ($null -eq $d) { $fail.Add('missing required field: description') }
            else {
                if ($d.Length -lt 1)    { $fail.Add('description is empty') }
                if ($d.Length -gt 1024) { $fail.Add("description is $($d.Length) chars (spec max: 1024)") }
            }

            if ($null -ne $compat -and $compat.Length -gt 500) {
                $fail.Add("compatibility is $($compat.Length) chars (spec max: 500)")
            }

            if ($body -gt 500) { $warn.Add("body is $body lines (spec recommends under 500)") }
        }
    }

    # References should sit one level below SKILL.md.
    Get-ChildItem -Path $skill.FullName -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -ne 'SKILL.md' } |
        ForEach-Object {
            $depth = ([System.IO.Path]::GetRelativePath($skill.FullName, $_.FullName) -split '[\\/]').Count
            if ($depth -gt 2) { $warn.Add("nested deeper than one level: $([System.IO.Path]::GetRelativePath($skill.FullName, $_.FullName))") }
        }

    if ($fail.Count) {
        Write-Host "FAIL  $($skill.Name)" -ForegroundColor Red
        $fail | ForEach-Object { Write-Host "        $_" -ForegroundColor Red }
        $errors++
    } elseif ($warn.Count) {
        Write-Host "warn  $($skill.Name)" -ForegroundColor Yellow
        $warn | ForEach-Object { Write-Host "        $_" -ForegroundColor Yellow }
        $warnings++
    } else {
        Write-Host "ok    $($skill.Name)" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "$errors failed, $warnings with warnings."
if ($errors -gt 0) { exit 1 }
