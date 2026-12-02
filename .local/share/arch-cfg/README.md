# arch-cfg

Bare Git repository: `~/.cfg`; working tree: `~`; remote: `git@github.com:xfn-less/arch-cfg.git`. `cfg` and `cfgtree` are aliases in `~/.bashrc`. Run path-based Git commands from `~` so paths below are relative to home. `status.showUntrackedFiles no` only hides untracked files from status; it does not ignore them.

## Day-to-day Git workflow

Edit tracked home files in place; no copy or install step:

```sh
cd ~
cfg status -sb
cfg diff
cfg add -u                 # changes/deletions to tracked files only
cfg diff --cached         # review before committing
cfg commit -m 'Describe change'
cfg push
```

New file: `cfg add .config/app/config.toml` (explicit path). To see hidden untracked files in a specific directory: `cfg status -uall -- .config/app/`. Avoid `cfg add .` or `cfg add -A` with no path: the working tree is your entire home directory.

Move a tracked file with `cfg mv old/path new/path`; it moves and stages both sides. If already moved with `mv`, **before committing** use `cfg add -A -- old/path new/path`; after `cfg add -u` has staged the deletion, also `cfg add new/path`. If the deletion was already committed, add the new path in another commit. After moving scripts, fix any relative paths inside them and references in this README.

`cfgtree` displays only tracked files; `tree -a -I '.git'` displays actual files including dotfiles but hides `.git` directories. The old `~/arch-config/backup-push.sh` targets the old repository and is not used for this bare repo.

## System configuration

Home files in this Git repository are edited in place. The files here are copies for root-owned locations; edit these sources and run only the relevant script again:

```sh
sh ~/.local/share/arch-cfg/privacy/apply-privacy.sh  # camera rules + WirePlumber mic rule; reboot for driver blacklist
sh ~/.local/share/arch-cfg/kanata/apply-kanata.sh   # checks keymaps, then restarts keyboards; keep a fallback input method
sh ~/.local/share/arch-cfg/mihomo/apply-mihomo.sh   # uses private config from ~/arch-work/xray-config/
```

Install the needed packages and private Mihomo configuration separately before running these scripts. They do not install an OS, create users, or manage secrets. Vis, msi-fan, and the inactive keyd fallback stay in the old `arch-config` repository.
