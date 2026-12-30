<#
.SYNOPSIS
  Check every skill in this repo against the Agent Skills spec.

.DESCRIPTION
  Structural rules only, from https://agentskills.io/specification (see
  skills/skill-intake/references/spec.md):
    - name: required, 1-64 chars, ^[a-z0-9]+(-[a-z0-9]+)*$, must match the directory
    - description: required, 1-1024 chars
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
            $fm = $lines[1..($end - 1)]
            $body = $lines.Count - $end - 1

            # Top-level keys only: a nested mapping (metadata:) is indented, so skip indented lines.
            $keys = $fm | Where-Object { $_ -match '^[^\s#][^:]*:' } |
                          ForEach-Object { ($_ -split ':', 2)[0].Trim() }

            foreach ($k in $keys) {
                if ($k -notin $known) {
                    if ($k -eq 'version') { $fail.Add("'version' is not a top-level field - move it under metadata") }
                    else { $fail.Add("unknown frontmatter field '$k'") }
                }
            }

            $nameLine = $fm | Where-Object { $_ -match '^name:' } | Select-Object -First 1
            $descLine = $fm | Where-Object { $_ -match '^description:' } | Select-Object -First 1

            if (-not $nameLine) { $fail.Add('missing required field: name') }
            else {
                $n = ($nameLine -split ':', 2)[1].Trim()
                if ($n -ne $skill.Name)            { $fail.Add("name '$n' does not match directory '$($skill.Name)'") }
                if ($n.Length -lt 1 -or $n.Length -gt 64) { $fail.Add("name is $($n.Length) chars (spec: 1-64)") }
                if ($n -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { $fail.Add("name '$n' breaks the charset rule (a-z 0-9, single hyphens)") }
            }

            if (-not $descLine) { $fail.Add('missing required field: description') }
            else {
                $d = ($descLine -split ':', 2)[1].Trim()
                if ($d.Length -lt 1)    { $fail.Add('description is empty') }
                if ($d.Length -gt 1024) { $fail.Add("description is $($d.Length) chars (spec max: 1024)") }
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
