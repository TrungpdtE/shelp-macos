# shelp

`shelp` is a lightweight offline cheat sheet CLI for developers.

It installs simple terminal commands such as `sgit`, `sdocker`, `spython`, and `sbrew`. Each command prints a plain text cheat sheet from the user's local machine.

No Homebrew, sudo, network access, colors, Markdown rendering, or external dependencies are required.

## Features

- Pure Bash macOS CLI
- PowerShell Windows 11 CLI
- Offline by default
- Installs into `~/.local/bin`
- Stores editable cheat sheets in `~/.local/share/shelp/cheatsheets`
- One command per cheat sheet line
- Plugin-style command generation from `.txt` files
- Interactive `shelp-config` editor for adding, editing, and deleting entries
- Idempotent installer
- No sudo required
- Works on Apple Silicon, Intel Macs, and Windows 11

## macOS Installation

Clone the repository and run:

```sh
./install.sh
```

The installer will:

- Create `~/.local/bin`
- Create `~/.local/share/shelp`
- Copy all cheat sheets
- Copy executable commands
- Generate commands for every `.txt` cheat sheet
- Add `~/.local/bin` to `PATH` in `~/.zshrc` if missing

Running `./install.sh` again keeps existing installed cheat sheets intact and only adds missing ones. `supdate` refreshes installed cheat sheets from the git checkout.

After installation, open a new terminal or run:

```sh
source ~/.zshrc
```

## Windows 11 Installation

Open PowerShell from the `windows` folder and run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

The Windows installer creates `%LOCALAPPDATA%\shelp`, generates `.cmd` commands, and adds `%LOCALAPPDATA%\shelp\bin` to the user PATH. Open a new Windows Terminal tab after installation.

## Usage

Show available commands:

```sh
shelp
```

Open a cheat sheet:

```sh
sgit
sdocker
spython
```

Installed default commands:

```text
sterminal
smacos
sgit
sgithub
sdocker
spython
sjava
snode
spostgres
snetwork
sssh
sprocess
sdisk
sbrew
shelp-config
```

Windows-specific commands include:

```text
spowershell
swindows
swinget
swsl
```

Edit installed cheat sheets interactively:

```sh
shelp-config
```

## Folder Structure

```text
shelp/
├── install.sh
├── uninstall.sh
├── README.md
├── LICENSE
├── bin/
├── cheatsheets/
├── scripts/
└── windows/
```

Installed user files:

```text
~/.local/bin/
~/.local/share/shelp/
└── cheatsheets/
```

Windows installed user files:

```text
%LOCALAPPDATA%\shelp\
├── bin\
└── cheatsheets\
```

## Customization

Edit the installed cheat sheets directly:

```sh
nano ~/.local/share/shelp/cheatsheets/git.txt
```

Each line should contain one command and a short description:

```text
git status             Check repository status
git add .              Stage all files
git commit -m "msg"    Commit changes
```

The executables always read from the installed cheat sheets, not from the repository copy.

On Windows, edit:

```text
%LOCALAPPDATA%\shelp\cheatsheets\git.txt
```

## Plugin Cheat Sheets

Add a new `.txt` file to the repository `cheatsheets/` directory:

```text
cheatsheets/aws.txt
cheatsheets/redis.txt
cheatsheets/kubernetes.txt
```

Run the installer again:

```sh
./install.sh
```

Commands are generated automatically:

```text
saws
sredis
sk8s
```

For most topics, the command is `s` plus the file name. `kubernetes.txt` uses the shorter command `sk8s`.

## Updating

From a git checkout:

```sh
./scripts/update.sh
```

After installation, the global command is also available:

```sh
supdate
```

The updater runs `git pull --ff-only` from the original git checkout and then runs `install.sh` again. Keep the cloned repository available if you want to use `supdate`.

On Windows, `supdate` pulls the original git checkout and runs `windows\install.ps1 -OverwriteCheatsheets`.

## Uninstall

Run:

```sh
./uninstall.sh
```

The uninstaller removes:

- `~/.local/share/shelp`
- Installed `shelp` commands from `~/.local/bin`
- The PATH line added by `install.sh`

It leaves unrelated shell configuration untouched.

On Windows:

```powershell
cd windows
.\uninstall.ps1
```

## License

MIT License. See [LICENSE](LICENSE).
