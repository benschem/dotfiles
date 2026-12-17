# Git config

Three layers, so the same committed config works on a laptop and a headless server:

- `.gitconfig`: portable, symlinked to `~/.gitconfig` on every machine. Aliases, colours, config. Nothing here needs a GUI.
- `~/.gitconfig.local`: identity and anything machine-specific. Copied from `.gitconfig.local.example` on first run and never touched again, so a work machine can use a different address, or none. Not committed.
- `.gitconfig.workstation`: the GUI-only settings, which make `code --wait` the editor and VS Code the merge tool. `setup.sh` appends an include of it to `~/.gitconfig.local`; `setup-server.sh` doesn't, so a server never sees it.

Git applies values in order and the last one wins, so the chain resolves base → identity → workstation overrides.

The workstation include has to be appended by `setup.sh`, not declared in `.gitconfig`. Git resolves a relative include path against the symlink's directory (`~/`), not the real file, so `path = .gitconfig.workstation` silently finds nothing and the whole layer vanishes without an error. An absolute path works, and it's only knowable at setup time.

Check what actually resolved with `git config --list --show-origin`. `git config --global --list` won't show included values. It reads that one file only, which makes an include look broken when it isn't.

## Two gitignores, deliberately

- `.gitignore_global`: symlinked to `~/.gitignore_global` and wired up by `excludesfile`. Applies to every repo on the machine: `.DS_Store`, tool caches, `**/.claude/settings.local.json`.
- `.gitignore`: this repo only. Everything in `.ssh/` except `config.example`, and the Claude Code state paths, which exist here purely because parts of `~` get symlinked back in.

These used to be one file, symlinked to `~/.gitignore` and doing both jobs. That meant `.ssh/config` was silently ignored in every repo, so in any project with that path it would never show up in `git status`, with nothing in the project to explain why.

The rule: a pattern only belongs in `.gitignore_global` if it's junk in any repo anywhere. When something is ignored and you can't see why:

```zsh
git check-ignore -v path/to/file
```
