# Operator Terminal

A fancy, pentest-tuned terminal for Ubuntu: GPU terminal + powerline prompt +
multiplexing + an operator-aware prompt that shows **who/where you are, your
engagement, VPN IP, and current target** at a glance. Green / grey / black
"hacker" theme.

```
   ╔══════════════════════════════════════════════════════════════════════╗
   ║  operator@host   🎯 acme-external  🛡 10.10.14.7  💀 10.10.11.23  🐍 ║
   ║   ~/home/                                main !2 ?1        13:37     ║
   ║   ❯                                                                  ║
   ╚══════════════════════════════════════════════════════════════════════╝
```

## Stack

| Layer        | Tool                         | Notes |
|--------------|------------------------------|-------|
| Terminal     | **WezTerm**                  | GPU, ligatures, built-in multiplexer, native themed tabs |
| Shell        | **zsh** + autosuggest + syntax-highlight | |
| Prompt       | **Starship** (`starship.toml`) | custom pentest segments |
| Multiplexer  | **WezTerm panes** locally · **tmux** for persistence | tmux themed to match (`tmux/tmux.conf`) |
| Banner / art | **figlet (green gradient) + fastfetch** | name + swappable startup logo (`fastfetch/`) |
| Cheats       | **navi** (`Ctrl-G`) | searchable, runnable one-liners (`navi/*.cheat`, one file per topic) |
| Font         | **JetBrainsMono Nerd Font**  | required for glyphs/icons |

## Install

> New here? Read **[SETUP.md](SETUP.md)** — step-by-step, and it explains why
> your current GNOME Terminal stays untouched.

```bash
git clone https://github.com/simonl01/operator-terminal ~/.operator-terminal
cd ~/.operator-terminal
./install.sh          # installs everything + symlinks configs (backs up existing)
# already have the tools? just relink:
./install.sh --links
chsh -s $(which zsh)  # OPTIONAL — only if you want zsh everywhere (see SETUP.md)
```

> **Personalize the banner (optional):** the launch banner reads `Operator` by
> default. To use your own name/handle without editing tracked files, create
> `~/.config/terminal/local.zsh` (git-ignored) with `export TERM_BANNER="YourName"`.
> See [`zsh/local.zsh.example`](zsh/local.zsh.example).

Then open **WezTerm** and set its font to `JetBrainsMono Nerd Font` (the config
already requests it). **Reload WezTerm config anytime with `CTRL+SHIFT+R`.**
Starship re-reads its config on every new prompt — just press Enter.

## Launching — quick reference

**WezTerm** (from GNOME: any terminal, the dock, or `CTRL+ALT+T`):

| Command | What |
|---|---|
| `wezterm` | open WezTerm (tied to the launching shell — closing it kills WezTerm) |
| `wt` | open WezTerm **detached** (helper in `.zshrc`; survives closing the parent) |
| `setsid -f wezterm` | detached, manual (if `wt` isn't loaded yet) |
| `nohup wezterm >/dev/null 2>&1 & disown` | detached fallback |
| dock / Activities → WezTerm | **detached by default — recommended** |
| `sudo update-alternatives --config x-terminal-emulator` | make WezTerm the `CTRL+ALT+T` default |

**tmux** (persistence layer — run inside WezTerm or on a remote box):

| Command | What |
|---|---|
| `tmux new -s ops` | new named session `ops` |
| `tmux attach -t ops` | reattach after a disconnect |
| `tmux ls` | list running sessions |
| `Ctrl+b` then `d` | detach (leave everything running) |

## The prompt — what each segment means

| Segment | Trigger | Source |
|---|---|---|
| `user@host`     | always (user turns **red** as root) | Starship `username`/`hostname` |
| 🎯 `engagement` | CWD is under `engagements/<name>/` | path-derived |
| 🛡 `VPN IP`     | `tun0` is up                        | `ip addr show tun0` |
| 💀 `TARGET`     | `$TARGET` is set                    | `target <ip>` helper |
| 🐍 `venv`       | a Python venv is active             | Starship `python` |
| dir · git · exit · clock | always                     | Starship built-ins |

Operator segments appear **only when relevant** — no VPN, no shield; no target,
no skull.

---

## ⌨ Keyboard shortcuts

**Leader = `CTRL+a`** (tmux-style): press and release it, *then* the next key.

### Panes (splitting the window)

| Keys | Action |
|---|---|
| **`CTRL+SHIFT+D`** | **split right** (no leader — easiest) |
| **`CTRL+SHIFT+E`** | **split down** (no leader) |
| `CTRL+a` then `v` / `\|` | split right (leader) |
| `CTRL+a` then `s` / `-` | split down (leader) |
| **`ALT+←/→/↑/↓`** | **move between panes** (no leader — easiest) |
| `CTRL+a` then `h / j / k / l` | move between panes (leader, vim-style) |
| `ALT+SHIFT+←/→/↑/↓` | resize the current pane |
| `CTRL+a` then `H / J / K / L` | resize the current pane (leader) |
| `CTRL+a` then `z` | zoom pane (fullscreen toggle) |
| `CTRL+a` then `x` | close current pane |

### Tabs

> **Panes ≠ tabs.** `CTRL+SHIFT+D`/`E` *split* the current tab into panes.
> The keys below switch between whole **tabs**.

| Keys | Action |
|---|---|
| **`ALT+1`…`ALT+9`** | **jump straight to tab N (no leader — easiest)** |
| **`CTRL+Tab` / `CTRL+SHIFT+Tab`** | next / previous tab |
| `CTRL+a` then `c` *(or `CTRL+SHIFT+T`)* | new tab |
| `CTRL+a` then `n` / `p` | next / previous tab (leader) |
| `CTRL+a` then `1`…`9` | jump to tab N (leader) |
| `CTRL+a` then `w` | tab navigator (pick from a list) |
| `CTRL+a` then `,` | rename tab (label it with the target/task) |
| `CTRL+SHIFT+W` | close tab |

### View / font

| Keys | Action |
|---|---|
| `CTRL+a` then `g` | **menu of your bookmarks → open a new tab there** (`mark`/`to`) |
| `CTRL+a` then `e` | menu of config files → open one in `$EDITOR` (new tab) |
| `CTRL+SHIFT+R` | **reload WezTerm config** (after editing `wezterm.lua`) |
| `CTRL` then `=` / `-` / `0` | font size up / down / reset |
| `CTRL+SHIFT+P` | command palette (search every action) |
| `CTRL+SHIFT+L` | debug overlay (font/GPU diagnostics) |

### Clipboard / scroll / search

| Keys | Action |
|---|---|
| `CTRL+SHIFT+C` / `CTRL+SHIFT+V` | copy / paste |
| `CTRL+a` then `[` *(or `CTRL+SHIFT+X`)* | copy mode (keyboard scroll + select) |
| `CTRL+SHIFT+F` | search scrollback |
| `CTRL+SHIFT+Space` | quick-select (grab URLs/hashes/paths by keyboard) |
| `CTRL+SHIFT+PageUp` / `PageDown` | scroll by page |
| `q` or `Esc` | exit copy mode / search |

> Screenshots aren't a WezTerm binding — they're a system shortcut.
> region → clipboard via Flameshot.

### Line editing (zsh — moving inside the command you're typing)

| Keys | Action |
|---|---|
| `CTRL+Left` / `CTRL+Right` | jump one **word** left / right |
| `Home` / `End`            | start / end of line |
| `CTRL+A` then `a`         | start of line *(`CTRL+A` alone is the mux leader — see note)* |
| `CTRL+E`                  | end of line |
| `CTRL+W`                  | delete word **before** cursor |
| `CTRL+Delete`             | delete word **after** cursor |
| `CTRL+U` / `CTRL+K`       | delete to start / end of line |
| `ALT+.`                   | insert last argument of previous command |

> **Why `CTRL+A` doesn't go to line-start:** the WezTerm multiplexer leader is
> `CTRL+A`, so it's intercepted before the shell. Use `Home`, or press
> `CTRL+A` then `a` to send a real `CTRL+A`. Prefer `CTRL+A` for line-start over
> the mux? Change `config.leader` in `wezterm.lua` to `CTRL+b` (then update the
> shortcuts above), and `CTRL+A` returns to the shell.

### Operator helpers (zsh commands, in `.zshrc`)

**Run `ops` to print this list any time** (green = the live menu in your shell).

| Command | Does |
|---|---|
| **`ops`**     | **list every operator helper (the menu)** |
| `target <ip>` | set `$TARGET` → shows 💀 in prompt (`target -c` clears) |
| `eng <name>`  | cd into `engagements/<name>/` (tab-completes; no-arg lists) |
| `vpnip`       | print current `tun0` IP |
| `ports <ip>`  | fast nmap top-port sweep *(check scope first)* |
| `serve [port]`| `python3 -m http.server` in CWD for file transfer |
| `rsh [lhost] [lport]` | print reverse-shell one-liners (defaults to your tun0 IP) |
| `listen [port]` | start a `nc` listener (uses `rlwrap` if present) |
| `ttyup`       | cheat block to upgrade a dumb shell to a full TTY |
| `b64 enc\|dec <s>` | base64 encode / decode |
| `urlenc <s>` / `urldec <s>` | URL encode / decode |
| `myip`        | external IP — only when you intend to expose your real source |
| `mark <name> [path]` | **bookmark a path** (no path = current dir); `mark` lists, `mark -d <name>` removes |
| `to <name>`   | **jump to a bookmark** — `cd` into a dir, or open a file in `$EDITOR` |
| `conf [name]` | show where the config files live (no arg), or open one in `$EDITOR` |
| `wt [args]`   | launch a **detached** WezTerm window (see below) |

### Bookmarks — pin any path you want at hand

`mark`/`to` let you save **any** path (a loot dir, a wordlist, a tool, an
engagement folder) and jump back to it instantly. Stored in
`~/.config/terminal/bookmarks`, so they **persist across sessions** — no editing
config files.

```bash
mark loot                       # bookmark the CURRENT dir as "loot"
mark wl /usr/share/seclists     # bookmark a specific path
mark notes ~/engagements/acme/notes.md   # files work too
mark                            # list all bookmarks
to wl                           # cd straight to /usr/share/seclists
to notes                        # opens the file in $EDITOR (it's a file)
mark -d wl                      # remove a bookmark
mark loot /new/path             # same name again = update it
```

- `to <name>` **cd**s into a directory, or **opens** a file in `$EDITOR`.
- Both `mark` and `to` **tab-complete** saved names.
- Inside WezTerm, **`CTRL+a` then `g`** pops a menu of your bookmarks and opens a
  **new tab** at the chosen one (reads the file live — new marks show up
  immediately, no reload).

> `conf` (config files) is the fixed, built-in list; `mark`/`to` is your own
> editable one. Different jobs: `conf` = "where's my config", `to` = "take me to
> my stuff".

### Searchable cheats — navi (`Ctrl-G`)

`ops` is the instant static list of *your functions*; **navi** is the searchable,
**runnable** layer over a cheatsheet of one-liners (reverse shells, nmap, SSH
tunnels, impacket…). navi **prompts for the `<args>` and runs the command** —
so you fuzzy-search "reverse shell", pick bash, and it fills your LHOST/LPORT.

| How | What |
|---|---|
| **`Ctrl-G`** (anywhere on the prompt) | fuzzy cheat picker (all sheets) → inserts the chosen command on your line, editable |
| **`cheats`** | **pick a sheet first** (core/recon/ad/pivot/utils), then browse just that one |
| **`cheats pivot`** | jump straight into one sheet by name |
| **`ops <term>`** | same search, pre-filtered (`ops` alone = the static list, unchanged) |
| `navi` | open the full browser directly |

The two work together but stay separate: **functions** live in `.zshrc` (shown by
`ops`); **runnable one-liners with args** live in the cheat file. No duplication.

**The cheats:** the whole `navi/` dir (symlinked to `~/.config/terminal/navi/`)
is loaded — **one file per topic**, all merged into the same `Ctrl-G` picker:

| File | Tags | Contents |
|---|---|---|
| `core.cheat`  | `shells, core`   | reverse shells, listener, TTY upgrade, HTTP server, file transfer |
| `recon.cheat` | `recon, web`     | nmap quick/full, ffuf, gobuster |
| `ad.cheat`    | `ad, windows`    | SMB enum, secretsdump, psexec |
| `pivot.cheat` | `pivot, tunnel`  | SSH `-L` / `-D` / `-R` forwards |
| `host-discovery-passive.cheat` | `passive, capture, process` | listen-only host enum — `capture` (live off iface) + `process` (read a pcap) sub-sections |
| `host-discovery-active.cheat` | `active, arp, sweep` | packet-emitting host enum — `arp` (L2) + `sweep` (L3 routed) sub-sections |
| `utils.cheat` | `utils`          | base64 decode, linpeas |

Filter to one set by typing its **tag** in the picker (e.g. `pivot`). It's wired
to your environment:

- `<lhost>` auto-suggests your **`tun0` IP** (pulled live)
- `<lport>`/`<rport>` offer common ports; `<wordlist>` offers SecLists paths
- `<rhost>`, `<user>`, `<password>`, `<domain>` are free-text prompts (no autofill)

**Add your own cheat** — drop a new `*.cheat` file in `navi/` (e.g. `cloud.cheat`)
or append to an existing one:
```
% cloud                                   # file-wide tags — include the filename so `cheats cloud` works
# Short description (this is what you search for)
some-command --flag <somevar>
$ somevar: printf 'option1\noption2\n'    # optional: suggestions for <somevar>
```
`<placeholders>` become prompts; the `$ var:` line (optional) supplies a value
list. Sources are scoped to their **`%` block** — repeat a `$ var:` in each block
(and file) that uses it, or the placeholder shows an empty picker. See
[`navi/README.md`](navi/README.md#sections-within-a-sheet). Community
cheatsheets: `navi repo browse`.

> **Full guide:** [`navi/README.md`](navi/README.md) — using navi, editing
> existing commands, adding new ones, value-source tricks, troubleshooting.

---

## Adding your own commands

Every helper lives in `zsh/.zshrc` (symlinked to `~/.zshrc`). Adding one is three
steps: **write it → register it in `ops` → reload.**

### Step 1 — write the function

Put it in the helpers block of `zsh/.zshrc` (anywhere among `target`, `rsh`, …).
A function is just `name() { … }`; `$1`, `$2` are its arguments, `$@` is all of
them. Always add a one-line `# comment` above it describing usage.

```bash
# webcheck <url>  → quick header + title + server fingerprint of a URL
webcheck() {
  [ -z "$1" ] && { echo "usage: webcheck <url>"; return 1; }
  curl -sSIL "$1" | grep -iE 'server:|location:|content-type:'
  echo "title: $(curl -sSL "$1" | grep -oiP '(?<=<title>).*?(?=</title>)' | head -1)"
}
```

An "info / cheat-sheet" command (like `rsh`/`ttyup`) is even simpler — just echo
the reference. A `<<'EOF' … EOF` heredoc keeps quoting sane:

```bash
# pe  → linux priv-esc quick checklist
pe() {
  cat <<'EOF'
sudo -l                       # misconfigured sudo
find / -perm -4000 2>/dev/null # SUID binaries  -> gtfobins
getcap -r / 2>/dev/null        # capabilities
crontab -l; ls -la /etc/cron*  # cron jobs
EOF
}
```

### Step 2 — register it in the `ops` menu

So it shows up when you run `ops`, add one `printf` line in the matching block of
the `ops()` function. The colour vars are already defined (`$c` cyan name,
`$r` reset, `$d` dim, `$g` green):

```bash
printf "  %swebcheck%s <url>    headers + title + server fingerprint\n" "$c" "$r"
```

Keep the command name in `%s…%s` (cyan) and pad the description so the columns
line up with the others.

### Step 3 — reload

```bash
source ~/.zshrc      # or just open a new tab / WezTerm window
ops                  # confirm it appears
webcheck https://example.com
```

### Tips

- **Tab-completion for a custom command** — mirror the `eng` pattern: write a
  `_name() { compadd <options> }` function and `compdef _name name`.
- **Aliases vs functions** — a fixed shortcut → `alias` (in the Aliases block);
  anything taking arguments or logic → a function.
- **Test before committing** — paste the function straight into your shell to try
  it; once happy, save it into `zsh/.zshrc`.
- **Safety** — for anything that touches a target (scans, requests), keep the
  `*(scope first)*` discipline; the helper is a convenience, not authorization.

---

## Customize

All config files are symlinked from this repo, so edits apply live (reload
WezTerm with `CTRL+SHIFT+R`; zsh/Starship just need a new prompt). Forgot where
a file is? Run **`conf`** to list them (it resolves each symlink to its repo
path), or **`conf <name>`** / **`CTRL+a` then `e`** to open one in your editor.

### Prompt (`starship/starship.toml`)

- **user@host display** — `[username]` and `[hostname]` modules:
  - shorten/remove the `@` → edit `[hostname]` `format = "[@$hostname ]($style)"`.
  - **hide host on your own box, show only when SSH'd into a target** → set
    `ssh_only = true` in `[hostname]`.
  - hide your username → set `show_always = false` in `[username]` (then it only
    appears as root or over SSH).
  - root warning colour → `style_root` in `[username]`.
- **Colours** — the `[palettes.operator]` block:
  - `eng_bg` = the green operator band · `user_bg` = the user@host band ·
    `dir_bg`/`git_bg`/`env_bg` = the grey bands · `muted` = clock/timing.
- **Segment order / which segments show** — the top-level `format = """…"""`
  string. Delete a `$module\` line to drop it; reorder to taste.
- **Clock format** — `time_format` in `[time]` (e.g. `"%H:%M"` to drop seconds).

### Banner (`zsh/.zshrc`)

- **Text** — set `export TERM_BANNER="YourName"` in `~/.config/terminal/local.zsh`
  (git-ignored), or edit the `figlet -f slant "${TERM_BANNER:-Operator}"` line
  directly. Browse fonts with `showfigfonts`; try `ANSI Shadow`, `Bloody`, `Big`.
- **Colour** — it's a green gradient via `awk` (256-colour greens `22 28 34 40 46`,
  dark→bright). Change those numbers for different shades, or replace the whole
  `awk` pipe with `lolcat` if you ever want rainbow back.
- **System art on/off** — the `fastfetch` line; remove it to drop the system
  block, or swap for `neofetch`.

### Startup drawing / logo (`fastfetch/config.jsonc`)

The drawing next to the system info is `fastfetch`'s logo. Change the `"logo"`
block in `fastfetch/config.jsonc` (symlinked to `~/.config/fastfetch/config.jsonc`):

| Want | Set in the `"logo"` block |
|---|---|
| **Your own ASCII art** (default) | `"type":"file"`, `"source":"~/.config/fastfetch/logo.txt"` — edit `fastfetch/logo.txt`, recolored by `"color"` |
| Keep the art's **own ANSI colors** | `"type":"file-raw"` (drop the `"color"` line) |
| A **built-in distro logo** | `"type":"builtin"`, `"source":"arch"` — list all: `fastfetch --list-logos` |
| A **real image** (WezTerm renders it) | `"type":"kitty"`, `"source":"~/pic.png"` |

Quick preview without editing the config:
```bash
fastfetch --list-logos                          # every built-in logo
fastfetch --logo arch                            # try one
fastfetch --logo-type file --logo ~/art.txt      # try a custom ASCII file
fastfetch --logo-type kitty --logo ~/pic.png     # try an image
```
Make a green-friendly ASCII drawing with `figlet`, `toilet`, `jp2a image.jpg`,
or [ASCII-art generators]; line-art recolors cleanly. Logo colour is the
`"color": { "1": "green" }` key.

### Terminal (`wezterm/wezterm.lua`)

- **Theme** — the `config.colors` table (green/grey/black). To use a prebuilt
  scheme instead, delete that table and set `config.color_scheme = "Tokyo Night"`.
- **Tab colours** — `config.colors.tab_bar` (`active_tab` = matrix green).
- **Tab bar position** — `config.tab_bar_at_bottom = true` to move it down.
- **Opacity** — `config.window_background_opacity` (1.0 = solid).
- **Font size / line spacing** — `config.font_size`, `config.line_height`.
  *If letter-tops ever look clipped, raise `line_height` (1.2 → 1.3).*
- **Glyph clipping won't go away?** — add `config.front_end = "WebGpu"`
  (or `"OpenGL"`); some GPU drivers clip until the renderer is switched.
- **Operator-shell isolation** — `config.default_prog = { "/usr/bin/zsh", "-l" }`
  makes WezTerm run zsh without changing your system shell. Delete it if you ran
  `chsh -s $(which zsh)`.

### Launching WezTerm detached from GNOME Terminal

When you type `wezterm` in GNOME Terminal it runs as a **child** of that shell —
the GNOME Terminal stays "busy" and closing it kills WezTerm. Three ways to make
WezTerm independent:

- **`wt`** — the helper in `.zshrc`: `wt() { setsid -f wezterm start "$@"; }`.
  It detaches from the controlling terminal, so you can close GNOME Terminal and
  WezTerm keeps running. (Manual equivalent: `setsid -f wezterm` or
  `nohup wezterm >/dev/null 2>&1 & disown`.)
- **App launcher / dock** — open WezTerm from Activities or pin it to the dock.
  Launched this way it's never tied to a terminal at all. *(Recommended.)*
- **Make it your default terminal** so `CTRL+ALT+T` opens it directly:
  `sudo update-alternatives --config x-terminal-emulator` → pick wezterm.

---

## Persistence for ops: tmux (ligolo-ng, SSH forwarding, msf sessions)

**Does WezTerm run ligolo-ng / SSH port-forwards / metasploit reverse shells &
sessions?** — **Yes, all of it, unchanged.** Those are programs and network
connections; the terminal emulator is irrelevant to them. WezTerm is a normal
terminal — it runs whatever you type.

The *only* WezTerm limitation is **persistence**: its panes/tabs are local, so
they don't survive a dropped SSH or a closed window. That's a problem for
long-running offensive processes — you don't want a flaky VPN to kill your
listener and every shell it caught. The fix isn't a different terminal; it's
**tmux as a persistence layer** *inside* WezTerm (and on your redirector).

| Run this inside tmux | Why |
|---|---|
| `nc`/`msfconsole`/C2 listeners | a dropped connection won't kill caught shells |
| ligolo-ng agent/proxy, `ssh -L/-R` tunnels | tunnel survives; detach & reattach |
| msf `sessions`, long Empire/Sliver ops | reattach after reconnect, sessions intact |

**Typical flow (remote redirector/VPS):**
```bash
ssh op@redirector
tmux new -s ops        # or `tmux attach -t ops` to resume
# …start your listeners / msf / ligolo here…
# Ctrl+b then d   → detach (everything keeps running)
# SSH drops? reconnect → tmux attach -t ops → shells still there
```

The included **`tmux/tmux.conf`** is themed to **match this setup exactly** —
same green/grey/black, same `Alt+Arrow` pane nav, same `|`/`-` splits, same
`Alt+1..9` window switching — so tmux feels identical to WezTerm. It's symlinked
to `~/.tmux.conf` by `install.sh`. (Copy it to a remote box with
`scp tmux/tmux.conf op@redirector:~/.tmux.conf`.)

**Prefix is `Ctrl+b`, not `Ctrl+a`** — deliberately, so it never collides with
WezTerm's `Ctrl+a` leader when you nest tmux inside WezTerm.
Mental model: **`Ctrl+a` = local WezTerm · `Ctrl+b` = tmux (usually remote)**.

| tmux keys | Action |
|---|---|
| `Ctrl+b` then `d` | **detach** (leave it running, reattach later) |
| `Ctrl+b` then `\|` / `-` | split right / down |
| `Alt+←/→/↑/↓` | move between panes (no prefix) |
| `Alt+1`…`5` | switch window (no prefix) |
| `Ctrl+b` then `c` | new window |
| `Ctrl+b` then `H/J/K/L` | resize pane |
| `Ctrl+b` then `r` | reload `~/.tmux.conf` |
| `tmux ls` · `tmux attach -t <name>` | list / reattach sessions |

> Prefer Zellij (modern, on-screen hints)? It's also installed; auto-start it in
> every shell by uncommenting the last line of `.zshrc`. tmux is recommended for
> ops because it's on virtually every target/redirector already.

---

## Files

```
projects/terminal/
├── install.sh              # installer + symlinker  (./install.sh [--links])
├── SETUP.md                # step-by-step setup guide
├── README.md               # this file
├── wezterm/wezterm.lua     # → ~/.config/wezterm/wezterm.lua
├── starship/starship.toml  # → ~/.config/starship.toml
├── tmux/tmux.conf          # → ~/.tmux.conf   (persistence layer, same theme)
├── fastfetch/config.jsonc  # → ~/.config/fastfetch/config.jsonc  (startup art)
├── fastfetch/logo.txt      # → ~/.config/fastfetch/logo.txt      (the drawing)
├── navi/*.cheat            # → ~/.config/terminal/navi/ (Ctrl-G cheats, one file per topic)
├── navi/README.md          # how to use navi + edit/add cheats
└── zsh/.zshrc              # → ~/.zshrc
```

---

## Later / ideas (not built yet)

- **`cheatto` — send a cheat into another pane.** Pick a cheat locally, inject the
  resolved command into a second pane (the SSH/foothold pane) for review instead
  of copy-pasting. WezTerm (`wezterm cli send-text --pane-id`) and tmux
  (`tmux send-keys -t`) both support it; land it without Enter so you confirm
  before firing. Keeps navi attacker-side while driving the remote shell.
