# Hyperfy workstation environment loop
[CmdletBinding()]
param(
  [switch]$Watch,
  [ValidateRange(15, 3600)][int]$IntervalSeconds = 300,
  [string]$RepositoryPath = (Get-Location).Path,
  [string]$ReportPath = (Join-Path $env:LOCALAPPDATA "Hyperfya\environment-status.json")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Get-CommandVersion([string]$Name, [string[]]$Arguments = @("--version")) {
  $command = Get-Command $Name -ErrorAction SilentlyContinue
  if (-not $command) { return $null }
  try {
    $value = (& $command.Source @Arguments 2>$null | Select-Object -First 1)
    if ($LASTEXITCODE -ne 0) { return $null }
    return [string]$value
  } catch { return $null }
}

function Invoke-HyperfyEnvironmentAudit {
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
  $architecture = [string]$os.OSArchitecture
  $terminal = Get-Command WindowsTerminal.exe -ErrorAction SilentlyContinue
  if (-not $terminal) {
    $terminal = Get-Command wt.exe -ErrorAction SilentlyContinue
  }

  $wsl = Get-Command wsl.exe -ErrorAction SilentlyContinue
  $wslStatus = if ($wsl) {
    (& $wsl.Source --status 2>&1 | Out-String).Trim()
  } else { "WSL command not found" }

  $nodeVersion = $null
  $npmVersion = $null
  $repoPackage = Join-Path $RepositoryPath "package.json"
  $nvmrcPath = Join-Path $RepositoryPath ".nvmrc"
  $expectedNode = if (Test-Path $nvmrcPath) { (Get-Content $nvmrcPath -Raw).Trim() } else { "22.11.0" }

  if (Test-Path $repoPackage) {
    $nodeVersion = Get-CommandVersion "node"
    $npmVersion = Get-CommandVersion "npm"
  }

  $checks = @(
    [pscustomobject]@{ name = "Windows Terminal"; ok = [bool]$terminal; detail = if ($terminal) { $terminal.Source } else { "Not found on PATH" } },
    [pscustomobject]@{ name = "WSL"; ok = [bool]$wsl; detail = $wslStatus },
    [pscustomobject]@{ name = "Hyperfy repository"; ok = (Test-Path $repoPackage); detail = $RepositoryPath },
    [pscustomobject]@{ name = "Node.js"; ok = ($nodeVersion -match "^v?$([regex]::Escape($expectedNode))$"); detail = "found=$nodeVersion expected=$expectedNode" },
    [pscustomobject]@{ name = "npm"; ok = ([version]($npmVersion -replace "[^0-9.].*$","") -ge [version]"10.0.0"); detail = "found=$npmVersion expected>=10.0.0" }
  )

  $result = [pscustomobject]@{
    schemaVersion = 1
    checkedAtUtc = [DateTime]::UtcNow.ToString("o")
    machine = $env:COMPUTERNAME
    os = $os.Caption
    osVersion = $os.Version
    osArchitecture = $architecture
    processor = $cpu.Name
    processorArchitecture = $cpu.Architecture
    terminalArchitectureHint = if ($architecture -match "ARM") { "ARM64 package" } else { "Use matching x64 package; do not install ARM64 ZIP" }
    checks = $checks
    passed = @($checks | Where-Object ok).Count
    failed = @($checks | Where-Object { -not $_.ok }).Count
  }

  $directory = Split-Path -Parent $ReportPath
  if (-not (Test-Path $directory)) { New-Item -ItemType Directory -Path $directory -Force | Out-Null }
  $result | ConvertTo-Json -Depth 6 | Set-Content -Path $ReportPath -Encoding UTF8

  Write-Host ""
  Write-Host "Hyperfy workstation audit: $($result.checkedAtUtc)" -ForegroundColor Cyan
  foreach ($check in $checks) {
    $symbol = if ($check.ok) { "[PASS]" } else { "[ACTION]" }
    $color = if ($check.ok) { "Green" } else { "Yellow" }
    Write-Host "$symbol $($check.name): $($check.detail)" -ForegroundColor $color
  }
  Write-Host "Summary: $($result.passed) passed, $($result.failed) need attention."
  Write-Host "Report: $ReportPath"
  return $result
}

do {
  $audit = Invoke-HyperfyEnvironmentAudit
  if ($Watch) {
    Write-Host "Next audit in $IntervalSeconds seconds. Press Ctrl+C to stop." -ForegroundColor DarkGray
    Start-Sleep -Seconds $IntervalSeconds
  }
} while ($Watch)
