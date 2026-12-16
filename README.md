# Ben's Dotfiles

My personal dotfiles and setup scripts for bootstrapping a machine with my preferred config and tooling.

- `setup.sh` for a developer workstation (macOS or Linux desktop).
- `setup-server.sh` for a headless Debian/Ubuntu box. It installs its own tools and skips anything that needs a GUI.

Safe to re-run. Doesn't overwrite existing config.

Re-run it after pulling. A pull can add a new symlink, and a tool used before the symlink exists can create its own file there, which this script then skips. If that happens, move anything you need from that file into the repo copy, delete it, and re-run.

## Workstation - macOS

### Prerequisites

Command line tools and Homebrew, neither of which the script can bootstrap:

```zsh
xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew update
```

### Clone and run

```zsh
git clone git@github.com:benschem/dotfiles.git ~/code/benschem/dotfiles
cd ~/code/benschem/dotfiles
chmod +x setup.sh
./setup.sh
```

That takes seconds and only touches config. To also install every package in the Brewfile (minutes, and it needs the network):

```zsh
./setup.sh --with-packages
```

### What it does

- Symlinks config into place: `.zshrc`, `.aliases`, `.gitconfig`, `.gitignore_global`, `.vimrc`, `.rspec`, `starship.toml`, `mise-global.toml`, `ghostty.config`, VS Code `settings.json`, `.ssh/config`, and the Claude Code config plus the skills and output styles I wrote
- Seeds `~/.gitconfig.local` with my identity, and wires in the workstation-only git settings (see [Git config](docs/git-config.md))
- Clones the three zsh plugins and installs starship
- Symlinks everything in `bin/` onto `PATH` via `~/.local/bin`
- Registers every LaunchAgent in `LaunchAgents/` (see [Maintenance jobs](docs/maintenance-jobs.md))
- With `--with-packages`, installs from the Brewfile

The Brewfile is the source of truth for what's installed. After installing something new run:

```zsh
brew bundle dump --file=~/code/benschem/dotfiles/Brewfile --force --describe
```

### Still manual

Log in to the GitHub CLI:

```zsh
gh auth login -s 'user:email' -w
```

Install a NerdFont [like this](https://github.com/romkatv/powerlevel10k?tab=readme-ov-file#meslo-nerd-font-patched-for-powerlevel10k) and set it in the terminal, or starship's icons won't render. Not needed in Ghostty, which embeds Symbols Nerd Font and falls back to it for any glyph the chosen font lacks. This is only for macOS Terminal and anything else that doesn't.

Language toolchains. mise, from the Brewfile, installs whatever version a project pins when you run `mise install` in it. The defaults for outside a project go in `mise-global.toml` via `mise use -g`:

- `mise use -g ruby@<version>`, then `bundler` and global gems: `gem install pry-byebug rake rails rspec rubocop-performance`
- `mise use -g node@<version>`, then `yarn`
- `sqlite` and `postgres`

## Server - Debian/Ubuntu

```bash
git clone git@github.com:benschem/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x setup-server.sh
./setup-server.sh
```

To also install zsh and starship:

```bash
./setup-server.sh --with-zsh
```

Installs CLI tools (`tmux`, `ncdu`, `jq`, `ripgrep`, `bat`, `fd`, `tree`, `htop`, `vim`, plus `git`, `curl`, `wget`, `unzip`, `ca-certificates`), symlinks the portable config, generates the `en_AU.UTF-8` locale that `.zshrc` expects, and enables the systemd timers.

It doesn't change the login shell. Confirm zsh works first by running `zsh` then `echo $0` (expect zsh). Then change it:

```bash
chsh -s "$(command -v zsh)"
```

Deliberately skipped: Homebrew, VS Code settings, launchd jobs, Ruby tooling, and the Claude Code config. Those are workstation concerns.

## More docs

- [Set up SSH](docs/ssh.md): generate a key, add it to GitHub or a server, and alias hosts
- [Git config](docs/git-config.md): how the three config layers and the two gitignores fit together
- [Maintenance jobs](docs/maintenance-jobs.md): the scheduled Docker build cache and Neural Engine cache cleanups

## Machine-local shell config

Same idea as [`~/.gitconfig.local`](docs/git-config.md), for the shell. Two paths that live in `~` and are never committed:

- `~/.aliases.local`: aliases and exports for one machine only.
- `~/.config/zsh/functions.local/*.zsh`: functions for one machine only.

`.zshrc` sources both at the very end if they exist, so they override anything the repo set. Neither is required. On a machine without them nothing happens and the shell starts normally.

This is where work tooling goes that doesn't belong in a public dotfiles repo or on the personal machine.

It replaces the `work-machine` branch, which did the same job by forking the whole repo and then needed merging forever. That branch is preserved as tag `archive/work-machine`.

Eg. Adding a work-only alias is now:

```zsh
echo "alias deploy='...'" >> ~/.aliases.local
```

## Adding new config

1. Add the file to this repo
2. Add a `link` call to `setup.sh`, and to `setup-server.sh` if it makes sense on a server
3. Update the README, or the doc in `docs/` that covers it
4. Commit and push

Three directories are globbed, so anything dropped in them is picked up with no script changes: `bin/` (scripts onto `PATH`), `LaunchAgents/` (macOS schedules), `systemd/` (Linux schedules). A script that doesn't apply to a given machine is expected to no-op itself instead of being filtered out by the setup script.
