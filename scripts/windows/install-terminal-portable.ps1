# Installs the pinned Windows Terminal ARM64 ZIP in a user-local portable directory.
# Run from PowerShell on Windows ARM64. This does not require elevation.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$releaseVersion = '1.25.3131.0'
$releaseUri = "https://github.com/microsoft/terminal/releases/download/v$releaseVersion/Microsoft.WindowsTerminal_$($releaseVersion)_arm64.zip"

$os = Get-CimInstance -ClassName Win32_OperatingSystem
$buildNumber = [int]$os.BuildNumber
$processArchitecture = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
if ($processArchitecture -ne 'Arm64') {
    throw "This package is ARM64-only. Detected Windows process architecture: $processArchitecture."
}
if ($buildNumber -lt 19041) {
    throw "Windows build $buildNumber is below the documented minimum build 19041."
}

$toolsRoot = Join-Path $env:LOCALAPPDATA 'Hyperfya\Tools'
$installDirectory = Join-Path $toolsRoot "WindowsTerminal\$releaseVersion-arm64"
$archivePath = Join-Path $env:TEMP "Microsoft.WindowsTerminal_$($releaseVersion)_arm64.zip"

if (Test-Path -LiteralPath $installDirectory) {
    throw "Destination already exists: $installDirectory. Inspect it before choosing a different destination; this script will not overwrite it."
}

New-Item -ItemType Directory -Path $toolsRoot -Force | Out-Null
try {
    Invoke-WebRequest -Uri $releaseUri -OutFile $archivePath
    New-Item -ItemType Directory -Path $installDirectory -Force | Out-Null
    Expand-Archive -LiteralPath $archivePath -DestinationPath $installDirectory

    $terminalExecutables = @(Get-ChildItem -LiteralPath $installDirectory -Filter 'WindowsTerminal.exe' -File -Recurse)
    if ($terminalExecutables.Count -ne 1) {
        throw "Expected exactly one WindowsTerminal.exe after extraction; found $($terminalExecutables.Count)."
    }

    $terminalExecutable = $terminalExecutables[0].FullName
    $portableMarker = Join-Path $terminalExecutables[0].DirectoryName '.portable'
    New-Item -ItemType File -Path $portableMarker | Out-Null

    Write-Host "Portable Windows Terminal extracted successfully."
    Write-Host "Executable: $terminalExecutable"
    Write-Host "Portable marker: $portableMarker"
    Write-Host 'Launch WindowsTerminal.exe to complete first-run initialization.'
}
catch {
    if (Test-Path -LiteralPath $installDirectory) {
        Remove-Item -LiteralPath $installDirectory -Recurse -Force
    }
    throw
}
finally {
    if (Test-Path -LiteralPath $archivePath) {
        Remove-Item -LiteralPath $archivePath -Force
    }
}
