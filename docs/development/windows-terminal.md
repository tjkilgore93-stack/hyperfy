# Windows Terminal development environment

This guide defines an optional Windows workstation interface for Hyperfy development. It does not change the Linux/Ubuntu runtime or deployment architecture.

## Platform and architecture gate

The linked `Microsoft.WindowsTerminal_1.25.3131.0_arm64.zip` is an **ARM64 Windows** build. Do not use it on x64 Intel/AMD Windows, Linux, or the current iSH/Alpine i686 environment.

Check the Windows host before downloading:

```powershell
Get-CimInstance Win32_OperatingSystem |
  Select-Object Caption, Version, BuildNumber, OSArchitecture

Get-CimInstance Win32_Processor |
  Select-Object -First 1 Name, Architecture
```

Use the ARM64 ZIP only on Windows on ARM. For x64 Windows, obtain the x64 asset from the same official release. Windows Terminal requires Windows 10 version 2004 (build 19041) or later.

Official release: https://github.com/microsoft/terminal/releases/tag/v1.25.3131.0

## Portable installation (ARM64 ZIP)

1. Download the ARM64 ZIP from the official release page.
2. Extract it to a user-writable tools directory, for example `$env:LOCALAPPDATA\Programs\WindowsTerminal-1.25.3131.0-arm64`.
3. Create an empty `.portable` file beside `WindowsTerminal.exe`.
4. Launch `WindowsTerminal.exe` and confirm that a `settings` directory appears beside it.
5. Keep the extracted version and its settings together when moving or upgrading the portable installation.

Portable ZIP distributions do not automatically update. Review and install future stable releases deliberately. Do not overwrite a working installation until the replacement has been tested.

## Hyperfy development profile

Use Windows Terminal as the host UI and WSL2/Ubuntu as the primary Linux development shell. Keep build tools and project dependencies inside the Linux environment rather than mixing Windows and Linux Node installations.

Recommended baseline for this repository:

- Node.js: `22.11.0` (matches `.nvmrc`)
- npm: `10.0.0` or newer
- Git and Linux native build prerequisites required by project dependencies

From a WSL Ubuntu shell:

```bash
cd ~/projects
git clone https://github.com/hyperfy-xyz/hyperfy.git
cd hyperfy
node --version
npm --version
npm install
```

Use the repository's own `package.json` scripts; do not invent alternate build commands:

```bash
npm run dev
npm run build
npm test
npm run lint
```

The normal Hyperfy project workspace remains `~/projects/hyperfy-world-lab` when following the separate demo-world setup. Do not replace an existing workspace or clone over an existing directory; inspect it first.

## Suggested Windows Terminal tabs

Create profiles through Settings rather than replacing the entire settings file:

- **Hyperfy — Ubuntu**: command line `wsl.exe -d Ubuntu` (adjust the distribution name to the installed WSL distribution).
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

- [ ] Confirm the Windows host is ARM64 before using the ARM64 ZIP.
- [ ] Confirm Windows build is 19041 or later.
- [ ] Launch the portable Terminal and confirm its adjacent `settings` directory is created.
- [ ] Confirm the intended WSL distribution starts.
- [ ] Confirm `node --version` is `v22.11.0` and npm is at least 10.
- [ ] Run `npm test` and `npm run lint` from the Hyperfy repository.
- [ ] Confirm no secrets or production credentials are stored in profiles or settings.

This guide documents the integration. Actual workstation installation and runtime verification must be completed on a compatible Windows host.
