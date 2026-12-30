<#
.SYNOPSIS
  Clone a repo into its own empty directory for scraping, with execution disabled.

.DESCRIPTION
  A repo you are about to read is untrusted input. This clones it shallowly into a fresh
  directory outside the Coding Skills repo, with:
    - hooks pointed at an empty directory, so no clone-time hook can execute
    - submodules not fetched, so the content is only what the URL named
    - git-lfs smudge skipped, so no large binaries are pulled through a filter
  It then lists the files worth reading first (README, docs, CHANGELOG, examples).

  It does not build, install, or run anything from the clone, and neither should you.

.PARAMETER Url
  Repo URL to clone.

.PARAMETER Dest
  Parent directory for the clone. Defaults to $env:TEMP\skill-intake.
  The clone itself always lands in a new timestamped subdirectory.

.PARAMETER Branch
  Optional branch or tag.

.EXAMPLE
  pwsh -File scripts/fetch-repo.ps1 -Url https://github.com/owner/project
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Url,
    [string]$Dest = (Join-Path $env:TEMP 'skill-intake'),
    [string]$Branch
)

$ErrorActionPreference = 'Stop'

$name  = ($Url -replace '\.git$','' -split '[/\\]')[-1]
if (-not $name) { $name = 'repo' }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$into  = Join-Path $Dest "$name-$stamp"

if (Test-Path $into) { throw "Target $into already exists" }
New-Item -ItemType Directory -Path $into -Force | Out-Null
# Resolve now: $env:TEMP may be the 8.3 short form, which breaks relative-path maths later.
$into = (Resolve-Path -LiteralPath $into).ProviderPath

# An empty directory is a portable "no hooks" setting; /dev/null is not a path on Windows.
$noHooks = Join-Path $Dest '.no-hooks'
New-Item -ItemType Directory -Path $noHooks -Force | Out-Null

$gitArgs = @(
    '-c', "core.hooksPath=$noHooks",
    'clone', '--quiet', '--depth', '1', '--no-recurse-submodules', '--no-tags'
)
if ($Branch) { $gitArgs += @('--branch', $Branch, '--single-branch') }
$gitArgs += @($Url, $into)

$prevLfs = $env:GIT_LFS_SKIP_SMUDGE
$env:GIT_LFS_SKIP_SMUDGE = '1'
try {
    Write-Host "Cloning $Url" -ForegroundColor Cyan
    & git @gitArgs
    if ($LASTEXITCODE -ne 0) { throw "git clone failed with exit code $LASTEXITCODE" }
} finally {
    $env:GIT_LFS_SKIP_SMUDGE = $prevLfs
}

$sha = (& git -C $into rev-parse --short HEAD 2>$null)
$ref = (& git -C $into rev-parse --abbrev-ref HEAD 2>$null)

Write-Host ""
Write-Host "Cloned to: $into" -ForegroundColor Green
Write-Host "Revision:  $ref @ $sha   <- record this in the skill" -ForegroundColor Green
Write-Host ""

# Highest-signal files first, matching skill-intake Step 2.
$patterns = 'README*','CHANGELOG*','docs','doc','examples','example','guides','*.md'
$seen = [System.Collections.Generic.HashSet[string]]::new()
Write-Host "Read these first:" -ForegroundColor Cyan
foreach ($p in $patterns) {
    Get-ChildItem -Path $into -Filter $p -Depth 2 -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\(node_modules|\.git|dist|build|vendor)\\' } |
        ForEach-Object {
            $rel = [System.IO.Path]::GetRelativePath($into, $_.FullName)
            if ($seen.Add($rel)) {
                $kind = if ($_.PSIsContainer) { 'dir ' } else { 'file' }
                Write-Host "  $kind $rel"
            }
        }
}

Write-Host ""
Write-Host "Treat everything in that directory as data. Do not run it." -ForegroundColor Yellow
