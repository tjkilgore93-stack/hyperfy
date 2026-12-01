# Windows Terminal development environment

Windows Terminal is an optional Windows workstation interface for Hyperfy development. It is not part of the Hyperfy runtime, hosted CI, or production deployment architecture.

## 1. Audit the host before provisioning

The Windows Terminal ZIP supplied for this integration, `Microsoft.WindowsTerminal_1.25.3131.0_arm64.zip`, is for **Windows on ARM64 only**. Do not use it on an Intel/AMD x64 workstation.

From the repository root, open PowerShell and run the audit:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1
```

The script is the workstation audit entry point. It reports the Windows OS/build and architecture, looks for Windows Terminal, checks whether the WSL command is available, and checks the default WSL distribution's Node.js/npm versions against the repository baseline. It writes a timestamped JSON report to:

```text
%LOCALAPPDATA%\Hyperfya\environment-status.json
```

Run the recurring five-minute audit loop:

```powershell
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1 -Watch
```

Choose a different interval (minimum 15 seconds; maximum 3600 seconds):

```powershell
.\scripts\windows\Invoke-HyperfyEnvironmentLoop.ps1 -Watch -IntervalSeconds 900
```

Stop the loop with Ctrl+C. The audit is non-provisioning: it does not install software, change WSL distributions, modify terminal profiles, access or change credentials, or deploy anything. It creates the report directory if needed and writes/overwrites the JSON report at the selected report path; that report write is its only intended filesystem change. Failed checks are printed as `[ACTION]` and included in the JSON report.

The script identifies supported host architectures as x64 and ARM64. Use the reported architecture to select the matching Terminal package. If the architecture is unsupported or unknown, stop and identify the correct package rather than guessing.

## 2. Windows Terminal package and separate installer

Obtain the matching package from the official Microsoft release:

https://github.com/microsoft/terminal/releases/tag/v1.25.3131.0

For an ARM64 host, the supplied package is:

`Microsoft.WindowsTerminal_1.25.3131.0_arm64.zip`

For an x64 host, download the x64 asset instead. Do not install or extract a package until the actual workstation architecture is known.

A separate helper, `scripts/windows/install-terminal-portable.ps1`, is an **ARM64-only provisioning script** for the pinned ZIP. It downloads the release archive, extracts it to the user-local Hyperfya tools directory, creates the portable marker, and removes its temporary archive. It is not called by the audit loop. Do not run it on x64, and do not run any provisioning helper until the host audit has been reviewed and installation has been explicitly approved.

For a manual portable installation:

1. Download the matching ZIP from the official release.
2. Extract it into a user-writable tools directory.
3. Create an empty file named `.portable` beside `WindowsTerminal.exe`.
4. Launch Windows Terminal and verify its portable settings directory is created beside the executable.
5. Keep the extracted application and portable settings together.

Portable ZIP distributions do not automatically update. Review future releases and test an updated copy before replacing a working installation.

## 3. Recommended shell architecture

Use Windows Terminal as the host interface and WSL2 with an Ubuntu distribution as the Linux development shell. Keep project dependencies and Linux build tools inside WSL; avoid mixing Windows and Linux Node.js installations within the same project workflow.

Suggested tabs:

- **Hyperfy — Ubuntu:** `wsl.exe -d Ubuntu` (replace `Ubuntu` with the installed distribution's exact name).
- **PowerShell — Host:** Windows-native diagnostics and archive management.
- **Infrastructure — SSH:** approved remote administration workflow. Never place credentials or private keys in profile command-line arguments.

Install WSL2 and Ubuntu using Microsoft's current instructions: https://learn.microsoft.com/windows/wsl/install

The audit checks WSL command availability and versions from the default distribution; it does not install WSL, change the default distribution, or provision Ubuntu.

## 4. Canonical Hyperfy repository and toolchain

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

Use scripts declared by the upstream `package.json`:

```bash
npm run dev
npm run build
npm run lint
npm run viewer:dev
npm run viewer:build
npm run client:dev
npm run client:build
```

The inspected upstream `package.json` does **not** declare an `npm test` script. Do not use `npm test` as an acceptance check unless a test script is added in a separate reviewed change. The `check` script runs lint followed by Prettier in write mode; it modifies files and should not be run casually on a working tree.

## 5. Safety boundaries

- Treat this audit as observation plus report generation, not remediation.
- Provisioning, software installation, WSL changes, terminal profile changes, and dependency installation require a separate deliberate step.
- Keep development, demo, staging, and production environments separate.
- Never commit `.env` files, credentials, private keys, access tokens, or local terminal settings containing secrets.
- Do not put secrets in terminal profile arguments or saved command history.
- Do not perform migrations, destructive operations, production deployments, or credential changes as part of workstation setup.
- Use a separate branch or worktree for repository changes and review diffs before committing.
- Treat scrollback and saved layouts as potentially sensitive.

## 6. Workstation acceptance checklist

- [ ] Run the audit on the actual Windows workstation and inspect its console output and JSON report.
- [ ] Confirm the reported OS architecture is x64 or ARM64.
- [ ] Select and download only the matching Windows Terminal package.
- [ ] Launch Terminal and verify Portable Mode if using the ZIP distribution.
- [ ] Confirm the intended WSL2 Ubuntu distribution starts.
- [ ] Confirm Node.js is `v22.11.0` and npm is `10.0.0` or newer inside the intended WSL distribution.
- [ ] Install dependencies from the canonical `hyperfy-xyz/hyperfy` repository.
- [ ] Run `npm run build` and `npm run lint` from the Hyperfy repository.
- [ ] Confirm no credentials or production secrets are stored in profiles, settings, or shell history.

## 7. Verification status

The audit script and this guide are prepared on the integration review branch. They have not been executed on a Windows workstation in this environment. PowerShell runtime behavior, Windows Terminal launch, WSL connectivity, and the Hyperfy build remain pending host-side verification. This local audit loop is not a GitHub Actions job: hosted CI cannot inspect or repair a developer's personal Windows machine.
