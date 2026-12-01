# Windows Terminal development environment

Windows Terminal is an optional Windows workstation interface for Hyperfy development. It is not part of the Hyperfy runtime, CI system, or production deployment architecture.

## 1. Choose the correct Windows Terminal package

The ZIP supplied for this integration, `Microsoft.WindowsTerminal_1.25.3131.0_arm64.zip`, is specifically for **Windows on ARM64**. It is not the correct package for Intel/AMD x64 Windows.

Before downloading, inspect the host:

```powershell
Get-CimInstance Win32_OperatingSystem |
  Select-Object Caption, Version, BuildNumber, OSArchitecture

Get-CimInstance Win32_Processor |
  Select-Object -First 1 Name, Architecture
```

Select the matching architecture asset from the official release page. Do not install the ARM64 ZIP until Windows ARM64 is confirmed.

Official release: https://github.com/microsoft/terminal/releases/tag/v1.25.3131.0

## 2. Optional portable installation

For the matching ZIP asset:

1. Download it from the official Microsoft Terminal release.
2. Extract it into a user-writable tools directory.
3. To enable Portable Mode, create an empty file named `.portable` beside `WindowsTerminal.exe`.
4. Launch Windows Terminal and verify that its portable settings directory is created beside the executable.
5. Keep the extracted application and its portable settings together.

Portable ZIP distributions do not automatically update. Review future releases and test an updated copy before replacing a working installation.

## 3. Recommended Hyperfy shell architecture

Use Windows Terminal as the host interface and WSL2 with an Ubuntu distribution as the Linux development shell. Keep project dependencies and Linux build tools inside WSL; avoid mixing Windows and Linux Node.js installations within the same project workflow.

Suggested tabs:

- **Hyperfy — Ubuntu:** `wsl.exe -d Ubuntu` (replace `Ubuntu` with the installed distribution's exact name).
- **PowerShell — Host:** Windows-native diagnostics and archive management.
- **Infrastructure — SSH:** approved remote administration workflow. Never place credentials or private keys in profile command-line arguments.

Install WSL2 and Ubuntu using Microsoft's current instructions: https://learn.microsoft.com/windows/wsl/install

## 4. Hyperfy repository toolchain

Use the canonical upstream repository:

```bash
mkdir -p ~/projects
cd ~/projects
git clone https://github.com/hyperfy-xyz/hyperfy.git
cd hyperfy
```

The repository pins Node.js `22.11.0` in `.nvmrc` and declares npm `>=10.0.0` in `package.json`. Use a Node version manager inside WSL to install and select the pinned Node version.

```bash
node --version
npm --version
npm install
```

Use scripts actually declared by the repository's `package.json`:

```bash
npm run dev
npm run build
npm run lint
npm run viewer:dev
npm run viewer:build
npm run client:dev
npm run client:build
```

The current upstream `package.json` does **not** declare an `npm test` script. Do not use `npm test` as an integration acceptance check unless a test script is added in a separate, reviewed change. The `check` script runs lint followed by Prettier in write mode; do not run it casually on a working tree because it modifies files.

## 5. Security and environment boundaries

- Windows Terminal is an interface; it does not replace Linux runtime services, CI, or deployment.
- Keep development, demo, staging, and production environments separate.
- Never commit `.env` files, credentials, private keys, access tokens, or local terminal settings containing secrets.
- Do not put secrets in terminal profile arguments or saved command history.
- Do not perform migrations, destructive operations, production deployments, or credential changes as part of workstation setup.
- Use a separate branch or worktree for repository changes and review diffs before committing.
- Treat scrollback and saved layouts as potentially sensitive.

## 6. Workstation acceptance checklist

- [ ] Confirm Windows version and processor architecture.
- [ ] Download only the matching Windows Terminal architecture package.
- [ ] Launch Terminal and verify Portable Mode if using the ZIP distribution.
- [ ] Install and launch the intended WSL2 Ubuntu distribution.
- [ ] Confirm Node.js is `v22.11.0` and npm is `10.0.0` or newer.
- [ ] Install dependencies from the canonical Hyperfy repository.
- [ ] Run `npm run build` and `npm run lint` from the Hyperfy repository.
- [ ] Confirm no credentials or production secrets are stored in profiles, settings, or shell history.

This guide documents the proposed workstation integration. Installation and runtime verification must be completed on the actual Windows host.


## Repeatable workstation audit loop

The repository includes `scripts/windows/Invoke-HyperfyEnvironmentLoop.ps1`. It performs a read-only workstation audit, checks Windows Terminal and WSL availability, checks the WSL Node.js/npm versions against the repository baseline, and writes a timestamped JSON status report under `%LOCALAPPDATA%\Hyperfya`.

Run a single audit from PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1
```

Run the recurring five-minute audit loop:

```powershell
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1 -Watch
```

Choose a different interval (minimum 15 seconds):

```powershell
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1 -Watch -IntervalSeconds 900
```

The audit is intentionally non-destructive: it does not install software, change WSL distributions, modify terminal profiles, touch credentials, or deploy anything. A failed check produces an action-needed result in the console and JSON report. Provisioning/remediation should be a separate explicitly approved step after the audit identifies the host architecture and missing prerequisite.

This is a local workstation loop, not a GitHub Actions job: hosted CI cannot inspect or repair a developer's personal Windows machine. CI remains responsible for repeatable repository tests/builds.


## Repeatable workstation audit loop

The repository includes `scripts/windows/Invoke-HyperfyEnvironmentLoop.ps1`. It performs a local, non-destructive workstation audit, checks Windows Terminal availability (including the Hyperfya portable installation directory), checks WSL availability, validates the WSL Node.js/npm versions against the repository baseline, and writes a timestamped JSON report under `%LOCALAPPDATA%\Hyperfya`.

Run one audit from PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1
```

Run the recurring five-minute audit loop:

```powershell
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1 -Watch
```

Choose a different interval (minimum 15 seconds):

```powershell
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1 -Watch -IntervalSeconds 900
```

The audit does not install software, change WSL distributions, modify terminal profiles, touch credentials, or deploy anything. It reports missing prerequisites for deliberate follow-up. It is a local workstation loop, not a GitHub Actions job: hosted CI cannot inspect or repair a developer's personal Windows machine.

## Workstation acceptance checklist

- [ ] Confirm Windows reports ARM64 and build 19041 or later.
- [ ] Run the portable installer and confirm it refuses to overwrite an existing destination.
- [ ] Launch Terminal and confirm its adjacent portable `settings` directory is created.
- [ ] Confirm the intended WSL2 distribution starts.
- [ ] Confirm `node --version` is `v22.11.0` and npm satisfies the repository engine requirement.
- [ ] Run `npm run build`, `npm test`, and `npm run lint` from the Hyperfy repository.
- [ ] Run the workstation audit and review its JSON report.
- [ ] Confirm no credentials or production secrets are stored in profiles, settings, or shell history.

This guide and its scripts prepare the workstation integration. Actual installation, PowerShell execution, WSL connectivity, and project build/test verification must be completed on the Windows workstation.
