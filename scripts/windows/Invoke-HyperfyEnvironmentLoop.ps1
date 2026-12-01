# Hyperfy workstation environment loop
[CmdletBinding()]
param(
  [switch]$Watch,
  [ValidateRange(15, 3600)][int]$IntervalSeconds = 300,
  [string]$ReportPath = (Join-Path $env:LOCALAPPDATA "Hyperfya\environment-status.json")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-HyperfyEnvironmentAudit {
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
  $architecture = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()

  $architectureSupported = $architecture -in @("X64", "Arm64")
  $architectureHint = switch ($architecture) {
    "Arm64" { "Use the Windows ARM64 package." }
    "X64"   { "Use the Windows x64 package; do not install the ARM64 ZIP." }
    default { "Unsupported or unknown architecture ($architecture); stop and identify the correct package." }
  }

  $terminalPath = $null
  $terminalCommand = Get-Command WindowsTerminal.exe -ErrorAction SilentlyContinue
  if (-not $terminalCommand) { $terminalCommand = Get-Command wt.exe -ErrorAction SilentlyContinue }
  if ($terminalCommand) {
    $terminalPath = $terminalCommand.Source
  } else {
    $portableRoot = Join-Path $env:LOCALAPPDATA "Hyperfya\Tools\WindowsTerminal"
    if (Test-Path -LiteralPath $portableRoot) {
      $portableExecutable = Get-ChildItem -LiteralPath $portableRoot -Filter "WindowsTerminal.exe" -File -Recurse |
        Sort-Object FullName -Descending |
        Select-Object -First 1
      if ($portableExecutable) { $terminalPath = $portableExecutable.FullName }
    }
  }

  $wsl = Get-Command wsl.exe -ErrorAction SilentlyContinue
  $wslStatus = "WSL command not found"
  $linuxNode = $null
  $linuxNpm = $null
  if ($wsl) {
    $wslStatus = (& $wsl.Source --status 2>&1 | Out-String).Trim()
    $versionOutput = (& $wsl.Source --exec sh -lc "node --version 2>/dev/null; npm --version 2>/dev/null" 2>$null | Out-String).Trim()
    $versions = @($versionOutput -split "\r?\n" | Where-Object { $_ -match "^v?\d+\.\d+\.\d+$" })
    if ($versions.Count -ge 1) { $linuxNode = $versions[0].Trim() }
    if ($versions.Count -ge 2) { $linuxNpm = $versions[1].Trim() }
  }

  $nodeOk = $linuxNode -eq "v22.11.0"
  $npmOk = $false
  try {
    if ($linuxNpm -match "^\d+\.\d+\.\d+$") { $npmOk = ([version]$linuxNpm -ge [version]"10.0.0") }
  } catch { $npmOk = $false }

  $checks = @(
    [pscustomobject]@{ name = "Windows architecture"; ok = $architectureSupported; detail = "$architecture; $architectureHint" },
    [pscustomobject]@{ name = "Windows Terminal"; ok = [bool]$terminalPath; detail = if ($terminalPath) { $terminalPath } else { "Not found in PATH or Hyperfya portable tools directory" } },
    [pscustomobject]@{ name = "WSL"; ok = [bool]$wsl; detail = $wslStatus },
    [pscustomobject]@{ name = "WSL Node.js"; ok = $nodeOk; detail = "found=$linuxNode expected=v22.11.0" },
    [pscustomobject]@{ name = "WSL npm"; ok = $npmOk; detail = "found=$linuxNpm expected>=10.0.0" }
  )

  $result = [pscustomobject]@{
    schemaVersion = 1
    checkedAtUtc = [DateTime]::UtcNow.ToString("o")
    machine = $env:COMPUTERNAME
    os = $os.Caption
    osVersion = $os.Version
    osBuild = $os.BuildNumber
    osArchitecture = $architecture
    processor = $cpu.Name
    processorArchitecture = $cpu.Architecture
    terminalArchitectureHint = $architectureHint
    checks = $checks
    passed = @($checks | Where-Object ok).Count
    failed = @($checks | Where-Object { -not $_.ok }).Count
  }

  # Writing the requested JSON report is the audit's only filesystem change.
  $directory = Split-Path -Parent $ReportPath
  if ($directory -and -not (Test-Path -LiteralPath $directory)) {
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
  }
  $result | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $ReportPath -Encoding UTF8

  Write-Host ""
  Write-Host "Hyperfy workstation audit: $($result.checkedAtUtc)" -ForegroundColor Cyan
  foreach ($check in $checks) {
    $symbol = if ($check.ok) { "[PASS]" } else { "[ACTION]" }
    $color = if ($check.ok) { "Green" } else { "Yellow" }
    Write-Host "$symbol $($check.name): $($check.detail)" -ForegroundColor $color
  }
  Write-Host "Summary: $($result.passed) passed, $($result.failed) need attention."
  Write-Host "Report: $ReportPath"
}

do {
  Invoke-HyperfyEnvironmentAudit
  if ($Watch) {
    Write-Host "Next audit in $IntervalSeconds seconds. Press Ctrl+C to stop." -ForegroundColor DarkGray
    Start-Sleep -Seconds $IntervalSeconds
  }
} while ($Watch)
