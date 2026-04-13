# Dotfiles Backup

This repository mirrors selected files from the home directory so restore paths stay obvious:

- `home/.config/noctalia`
- `home/.config/niri`
- `home/.config/yazi`
- `home/.config/nvim`
- `home/.wezterm.lua`
- `home/.local/share/icons/Custom-Proxy`
- `home/.icons`
- `home/AppImages/.icons`
- `inventory/apps.txt`

## Notes

- Noctalia stores user configuration in `~/.config/noctalia/`.
- Symlinked Noctalia plugins are copied into the backup as real files so the repository stays self-contained.
- If Noctalia is ever installed manually instead of system-wide, its shell files also live in `~/.config/quickshell/noctalia-shell/`. The sync script backs that up when present.
- Runtime cache such as `~/.cache/noctalia/` is intentionally excluded from git.

## Refresh

Run:

```bash
./scripts/sync-from-home.sh
```
