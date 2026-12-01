# Windows Terminal development environment

This guide defines an optional Windows workstation interface for Hyperfy development. It does not change the Linux/Ubuntu runtime or deployment architecture.

## Platform and architecture gate

The pinned package `Microsoft.WindowsTerminal_1.25.3131.0_arm64.zip` is an **ARM64 Windows** build. Do not use it on x64 Intel/AMD Windows, Linux, or the current iSH/Alpine i686 environment.

Check the Windows host before downloading:

```powershell
Get-CimInstance Win32_OperatingSystem |
  Select-Object Caption, Version, BuildNumber, OSArchitecture

Get-CimInstance Win32_Processor |
  Select-Object -First 1 Name, Architecture
```

Use the ARM64 ZIP only on Windows on ARM. Windows Terminal requires Windows 10 version 2004 (build 19041) or later. The installer script checks the Windows process architecture (`Arm64`) and minimum build before downloading.

Official release: https://github.com/microsoft/terminal/releases/tag/v1.25.3131.0

## Portable installation (ARM64 ZIP)

From the repository root, run the user-local installer in PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\windows\install-terminal-portable.ps1
```

The script:
- Downloads the pinned ARM64 ZIP from the official Microsoft Terminal GitHub release.
- Checks that Windows reports an ARM architecture and build 19041 or later.
- Extracts to `%LOCALAPPDATA%\Hyperfya\Tools\WindowsTerminal\1.25.3131.0-arm64`.
- Places the `.portable` marker beside `WindowsTerminal.exe`.
- Refuses to overwrite an existing destination and removes a partial extraction if installation fails.

Launch the reported `WindowsTerminal.exe` path. Confirm that a `settings` directory appears beside the executable. Portable ZIP distributions do not automatically update. Review and install future stable releases deliberately; do not overwrite a working installation until the replacement has been tested.

## Hyperfy development profile

Use Windows Terminal as the host UI and WSL2/Ubuntu as the primary Linux development shell. Keep build tools and project dependencies inside the Linux environment rather than mixing Windows and Linux Node installations.

Recommended baseline for this repository:

- Node.js: `22.11.0` (matches `.nvmrc`)
- npm: `10.0.0` or newer
- Git and Linux native build prerequisites required by project dependencies

Check whether WSL and the expected Ubuntu distribution are already installed before attempting setup:

```powershell
wsl.exe --status
wsl.exe --list --verbose
```

If the distribution is not named `Ubuntu`, replace the name in the profile below with the exact name returned by `wsl.exe --list --verbose`. Do not install or modify WSL distributions as part of the Terminal installation step.

Add this profile object to the existing `profiles.list` array in Windows Terminal Settings. Preserve the existing settings and profiles; do not replace the whole settings file:

```json
{
  "name": "Hyperfy — Ubuntu",
  "commandline": "wsl.exe -d Ubuntu"
}
```

From a WSL Ubuntu shell, inspect the target directory before cloning so an existing project is never overwritten:

```bash
mkdir -p ~/projects
cd ~/projects
if [ -e hyperfy ]; then
  printf '%s\\n' 'A ~/projects/hyperfy directory already exists; inspect it before proceeding.'
else
  git clone https://github.com/hyperfy-xyz/hyperfy.git
fi
cd ~/projects/hyperfy
node --version
npm --version
```

Install and use the repository's pinned toolchain. The `.nvmrc` specifies Node.js `22.11.0`; use a Node version manager inside WSL if Node is not already at that version. npm must satisfy the repository's `package.json` engine requirement.

```bash
npm install
npm run dev
```

Use the repository's actual scripts for validation:

```bash
npm run build
npm test
npm run lint
```

The normal Hyperfy project workspace remains `~/projects/hyperfy-world-lab` when following the separate demo-world setup. Do not replace an existing workspace or clone over an existing directory; inspect it first.

## Suggested Windows Terminal tabs

- **Hyperfy — Ubuntu**: the WSL profile above.
- **PowerShell — Host**: Windows PowerShell or PowerShell 7 for Windows-native diagnostics and archive management.
- **SSH — Infrastructure**: use the approved SSH/SSM workflow for remote administration; do not put private keys, bearer tokens, passwords, or production secrets in profile arguments or checked-in settings.

A useful starting layout is one Ubuntu tab for the dev server, one Ubuntu tab for tests/builds, and one PowerShell tab for host-level checks.

## Operational and security boundaries

- Terminal is an interface, not a server runtime, CI runner, or deployment service.
- Keep Hyperfy's Linux/Ubuntu execution baseline authoritative.
- Keep development, demo, staging, and production environments separate.
- Never commit `.env`, credentials, private keys, access tokens, or local terminal settings containing secrets.
- Do not run migrations, destructive commands, production deployments, or credential changes as part of terminal setup.
- Use a separate branch/worktree for code changes and run the repository's tests before proposing a merge.
- Treat terminal scrollback and saved layouts as potentially sensitive; avoid leaving secrets in command output.

## Verification checklist

- [ ] Confirm the Windows host is ARM64 and build is 19041 or later.
- [ ] Run the installer from the repository root and confirm it refuses to overwrite an existing destination.
- [ ] Launch the portable Terminal and confirm its adjacent `settings` directory is created.
- [ ] Confirm the intended WSL distribution starts.
- [ ] Confirm `node --version` is `v22.11.0` and npm satisfies the repository engine requirement.
- [ ] Run `npm run build`, `npm test`, and `npm run lint` from the Hyperfy repository.
- [ ] Confirm no secrets or production credentials are stored in profiles or settings.

This guide and installer prepare the workstation integration. Actual installation, WSL connectivity, and project build/test verification must be completed on the Windows workstation.
