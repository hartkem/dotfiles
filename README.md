## Dotfiles

Configuation of preferences on mac os. 

Use `gnu stow` to sync wanted dotfiles for version control.

### Requirements
- git
- stow

### Installation


```
// clone into home dir
cd
git clone https://github.com/maxhartke/dotfiles.git
cd dotfiles

// stow PACKAGE_NAME to sync files to home dir
stow tmux
```

### Using Stow on Another Machine

Stow manages symlinks from this repo into your home directory. Each subdirectory (for example `nvim/`, `tmux/`, `zsh/`) mirrors the structure the files should have once linked. When you run `stow tmux`, Stow scans `tmux/` and creates matching symlinks in the target directory (defaults to `~` when running from the repo root).

Common commands:

- Preview what would be linked: `stow -nv tmux`
- Link a package into your home directory: `stow tmux`
- Explicitly choose a target directory: `stow -t ~/some/other/place tmux`
- Remove a package’s links: `stow -D tmux`

If you are setting up this repo on a fresh machine:

1. Clone the repo (see above) and `cd` into it.
2. Decide which packages you want, then run `stow <package>` for each.
3. If the machine already has a conflicting file, use `stow --adopt <package>` to move that file into the repo before linking, or clean it up manually.

Tip: run `stow -nv <package>` first so you can see all planned symlinks before applying them.

### Machine-Specific Paths

These dotfiles assume a base directory named `DEC`. By default everything points to `~/DEC`, but you can override that per machine:

```
# put this in ~/.zshenv or similar
export DEC_HOME="$HOME/Development/DEC"
export DEC_DEVEL="$DEC_HOME/devel"
```

- `DEC_HOME` sets the root of your DEC checkout (defaults to `~/DEC`).
- `DEC_DEVEL` points to the directory that holds active projects (defaults to `$DEC_HOME/devel`).

Neovim and other tools in this repo read these variables at startup, so once they are exported the config will pick up the custom locations automatically.
