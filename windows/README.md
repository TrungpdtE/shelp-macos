# shelp for Windows 11

This is the Windows 11 PowerShell version of `shelp`.

It installs local `.cmd` commands such as `shelp`, `sgit`, `sdocker`, `spowershell`, and `swinget`. Each command prints a plain text cheat sheet from the user's local machine.

No admin permission is required.

## Installation

Open PowerShell from the `windows` folder and run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

The installer will:

- Create `%LOCALAPPDATA%\shelp`
- Create `%LOCALAPPDATA%\shelp\bin`
- Copy all Windows cheat sheets
- Generate `.cmd` commands for every `.txt` cheat sheet
- Add `%LOCALAPPDATA%\shelp\bin` to the user PATH

Open a new Windows Terminal tab after installation.

## Usage

```powershell
shelp
sgit
sdocker
spowershell
swinget
swsl
```

Interactive editor:

```powershell
shelp-config
```

Update from the original git checkout:

```powershell
supdate
```

## Customization

Installed cheat sheets are stored in:

```text
%LOCALAPPDATA%\shelp\cheatsheets
```

Edit them directly or use:

```powershell
shelp-config
```

To create a new command, create a topic such as `aws`. `shelp-config` will create:

```text
%LOCALAPPDATA%\shelp\cheatsheets\aws.txt
%LOCALAPPDATA%\shelp\bin\saws.cmd
```

## Uninstall

From the `windows` folder:

```powershell
.\uninstall.ps1
```

This removes `%LOCALAPPDATA%\shelp` and removes its bin directory from the user PATH.
