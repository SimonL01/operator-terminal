# Setup Guide — Operator Terminal

Step-by-step install for the green/grey/black hacker terminal, **without
disturbing your current GNOME Terminal setup**. ~10 minutes.

---

## TL;DR

```bash
cd ~/.operator-terminal
./install.sh
```
Then open **WezTerm** → set its font to `JetBrainsMono Nerd Font`. Done. Your
GNOME Terminal is unchanged; WezTerm runs the operator shell.

---

## 0. Will this break my current terminal?  (No.)

Two independent layers:

- **Terminal emulator** — the window. Your GNOME Terminal profile (colors, font)
  lives in `dconf`. The installer never writes there → **untouched**.
- **Shell** — what runs inside. The installer adds `~/.zshrc` only; your
  `~/.bashrc` is left alone.

By default you get **two separate setups**:

| You open… | Runs | Looks like |
|---|---|---|
| GNOME Terminal (your current default) | bash + your existing config | exactly what you have now |
| WezTerm | zsh + banner + green Starship prompt | the new operator terminal |

This isolation comes from one line in `wezterm.lua`
(`config.default_prog = { "/usr/bin/zsh", "-l" }`) — WezTerm launches zsh itself,
so your system login shell stays bash. **You choose** whether the operator look
stays WezTerm-only or goes everywhere (see Step 5).

Nothing is overwritten silently — the installer backs up any existing
`~/.zshrc`, `starship.toml`, or `wezterm.lua` to `*.bak.<timestamp>` first.

---

## 1. Run the installer

```bash
cd ~/.operator-terminal
./install.sh
```

It installs (via apt + official repos): **zsh**, **WezTerm**, **Starship**,
**JetBrainsMono Nerd Font**, **figlet**, **fastfetch**, zsh plugins
(autosuggestions + syntax highlighting), and **tmux**/**Zellij**. Then it
symlinks the three config files into place.

> Re-run config linking only (no installs): `./install.sh --links`

---

## 2. Set the WezTerm font (one-time, required for icons)

The prompt uses Nerd Font glyphs (🛡 powerline arrows, git icons). The config
already requests `JetBrainsMono Nerd Font` — you just need it on the system,
which Step 1 handled. Verify:

```bash
fc-list | grep -i "JetBrainsMono Nerd Font"   # should print at least one line
```

If WezTerm shows boxes/tofu instead of icons, the font didn't install — re-run
`./install.sh` or install the font manually (see Troubleshooting).

---

## 3. Launch WezTerm

Open it from your app launcher, or:

```bash
wezterm
```

You should see:
- the green **Operator** banner + `fastfetch` system art on launch,
- a green/grey/black theme,
- a two-line Starship prompt ending in a green `❯`.

Reload the WezTerm config any time after edits: **`CTRL+SHIFT+R`**.

---

## 4. Try the operator features

```bash
target 10.10.11.23      # sets $TARGET → 💀 appears in the prompt
target                  # show current target
target -c               # clear it

# bring up a VPN (HTB/lab) → 🛡 tun0 IP auto-appears in the prompt
vpnip                   # print the tun0 address
eng                     # list engagements
eng <name>              # cd into engagements/<name>/  (🎯 appears in prompt)

serve 8000              # quick HTTP server in CWD
rsh 10.10.14.7 4444     # print reverse-shell one-liners
```

Multiplexing (leader = `CTRL+a`): `|` split right, `-` split down, `h/j/k/l`
move, `z` zoom, `c` new tab, `,` rename tab. Full list in `README.md`.

---

## 5. Choose how far the operator look spreads

**Option A — WezTerm only (default, recommended).**
Do nothing more. GNOME Terminal stays bash + your current setup; WezTerm is your
dedicated operator terminal. Best of both worlds.

**Option B — zsh + green prompt everywhere (incl. GNOME Terminal).**
```bash
chsh -s $(which zsh)     # then log out and back in
```
Now every terminal (GNOME Terminal too) runs zsh with the banner + Starship
prompt. GNOME Terminal's *window colors* stay whatever you set, but the prompt
becomes the green operator prompt. If you do this, delete the
`config.default_prog` line in `wezterm.lua` (no longer needed).

**Revert Option B:** `chsh -s $(which bash)`, log out/in.

---

## 6. (Optional) Make WezTerm your default terminal

Ubuntu's "default terminal" (what `CTRL+ALT+T` opens) is set via:
```bash
sudo update-alternatives --config x-terminal-emulator   # pick wezterm
```
Or just keep GNOME Terminal on `CTRL+ALT+T` and launch WezTerm from the dock
when you want operator mode — many people prefer this split.

---

## Uninstall / roll back

```bash
# restore your previous shell configs (installer kept timestamped backups)
ls -1 ~/.zshrc.bak.* ~/.config/starship.toml.bak.* ~/.config/wezterm/wezterm.lua.bak.* 2>/dev/null
# remove the symlinks
rm ~/.zshrc ~/.config/starship.toml ~/.config/wezterm/wezterm.lua
# (move a .bak back if you want your old one)
chsh -s $(which bash)    # only if you switched to zsh in Step 5
```
Removing the WezTerm package: `sudo apt remove wezterm`. None of this affects
your GNOME Terminal profile.

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| Boxes/tofu instead of icons | Font missing → re-run installer, or `mkdir -p ~/.local/share/fonts && curl -fLo ~/.local/share/fonts/JBM.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip && (cd ~/.local/share/fonts && unzip -o JBM.zip) && fc-cache -f`. Confirm WezTerm font name matches `fc-list \| grep JetBrains`. |
| No banner on launch | `figlet` not installed, or you're in a non-interactive shell. `sudo apt install figlet`. |
| Prompt looks plain (no segments/colors) | Starship not initialized. Check `command -v starship` and that `~/.config/starship.toml` exists (symlink). Open a new shell. |
| 🛡 VPN segment missing | `tun0` isn't up — expected when no VPN. `ip link show tun0` to confirm. |
| Custom segments lag the prompt | raise `command_timeout` in `starship.toml` (already 800ms). |
| WezTerm won't start zsh | `which zsh` — if not `/usr/bin/zsh`, update the path in `config.default_prog` in `wezterm.lua`. |
| Want GNOME Terminal to also use the Nerd Font | GNOME Terminal → Preferences → your profile → uncheck "Use system font", pick `JetBrainsMono Nerd Font`. (Optional, only if you do Step 5 Option B.) |

---

## File map

```
projects/terminal/
├── install.sh              # installer + symlinker  (./install.sh [--links])
├── SETUP.md                # this guide
├── README.md               # feature reference + keybindings
├── wezterm/wezterm.lua     # → ~/.config/wezterm/wezterm.lua
├── starship/starship.toml  # → ~/.config/starship.toml
└── zsh/.zshrc              # → ~/.zshrc
```
