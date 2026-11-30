-- ─────────────────────────────────────────────────────────────────────────────
--  Operator terminal — WezTerm config
--  GPU-accelerated, ligatures, fancy powerline tabs, tmux-style splits.
--  Has a built-in multiplexer, so you get panes/tabs without tmux/zellij for
--  local work. Leader key = CTRL+a (tmux-like).
-- ─────────────────────────────────────────────────────────────────────────────

local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

-- ── Operator shell, isolated ─────────────────────────────────────────────────
-- Run zsh (banner + Starship + helpers) ONLY inside WezTerm, WITHOUT changing
-- your system login shell. Your default terminal (GNOME Terminal) keeps using
-- bash and its own customization, fully untouched.
--   • Keep this line → GNOME Terminal = bash/your setup, WezTerm = operator zsh.
--   • If you later run `chsh -s $(which zsh)` to use zsh everywhere, delete it.
config.default_prog = { "/usr/bin/zsh", "-l" }

-- ── Appearance — custom "hacker" palette: green on grey/black ─────────────────
config.colors = {
  foreground    = "#b8ffb8",
  background    = "#0a0e0a",
  cursor_bg     = "#39ff14",
  cursor_border = "#39ff14",
  cursor_fg     = "#0a0e0a",
  selection_bg  = "#1b3a26",
  selection_fg  = "#d6ffd6",
  -- normal:  blk        red        grn        yel        blu        mag        cyn        wht
  ansi    = { "#10160f", "#d75f5f", "#39ff14", "#9bff66", "#3a7a3a", "#00cc44", "#5fd7af", "#9fbf9f" },
  brights = { "#3a4a3a", "#ff8787", "#5fff5f", "#c0ff8a", "#6abf6a", "#33ff77", "#87ffd7", "#e6ffe6" },
}
config.font = wezterm.font_with_fallback({
  { family = "JetBrainsMono Nerd Font", weight = "Medium" },
  "Symbols Nerd Font Mono",
  "Noto Color Emoji",
})
config.font_size = 12.0
config.line_height = 1.2   -- give glyphs vertical room (1.05 clipped letter-tops)
config.harfbuzz_features = { "calt=1", "clig=1", "liga=1" } -- ligatures on

-- Transparency + blur (looks great over a dark wallpaper)
config.window_background_opacity = 0.92
config.text_background_opacity = 1.0
config.macos_window_background_blur = 20 -- ignored on Linux but harmless

-- config.window_decorations = "INTEGRATED_BUTTONS | RESIZE"
config.enable_wayland = false -- use GNOME's own title bar and resize borders
config.initial_cols = 160
config.initial_rows = 45
config.adjust_window_size_when_changing_font_size = false
config.window_decorations = " TITLE | RESIZE"
config.window_padding = { left = 12, right = 12, top = 10, bottom = 8 }
config.scrollback_lines = 50000
config.enable_scroll_bar = false
config.audible_bell = "Disabled"
config.cursor_blink_rate = 500
config.default_cursor_style = "BlinkingBlock"

-- ── Tab bar — native (fancy) tabs, colored by the theme (no clipped caps) ─────
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_max_width = 32
config.window_frame = {
  font = wezterm.font({ family = "JetBrainsMono Nerd Font", weight = "Bold" }),
  font_size = 11.0,
  active_titlebar_bg = "#0a0e0a",
  inactive_titlebar_bg = "#0a0e0a",
}
config.colors.tab_bar = {
  background          = "#0a0e0a",
  active_tab         = { bg_color = "#00b341", fg_color = "#0a0e0a" }, -- matrix green
  inactive_tab       = { bg_color = "#161b16", fg_color = "#7ee787" },
  inactive_tab_hover = { bg_color = "#2a352a", fg_color = "#b8ffb8" },
  new_tab            = { bg_color = "#0a0e0a", fg_color = "#5f6f5f" },
  new_tab_hover      = { bg_color = "#161b16", fg_color = "#b8ffb8" },
}

local function tab_title(tab)
  local title = tab.tab_title
  if title and #title > 0 then return title end
  -- fall back to the foreground process basename
  local proc = tab.active_pane.foreground_process_name or ""
  return proc:gsub("(.*[/\\])(.*)", "%2")
end

wezterm.on("format-tab-title", function(tab)
  return " " .. (tab.tab_index + 1) .. ": " .. tab_title(tab) .. " "
end)

-- Right status: hostname + clock (the multiplexer's "session" feel)
wezterm.on("update-right-status", function(window, _)
  local date = wezterm.strftime("%a %d %b %H:%M:%S")
  window:set_right_status(wezterm.format({
    { Foreground = { Color = "#5f6f5f" } }, { Text = " 󰒋 " .. wezterm.hostname() .. "  " },
    { Foreground = { Color = "#39ff14" } }, { Text = "󰥔 " .. date .. " " },
  }))
end)

-- ── Quick-edit: LEADER+e pops a menu of config files, opens one in $EDITOR ────
local HOME = os.getenv("HOME")
local CONFIG_FILES = {
  { id = HOME .. "/.zshrc",                         label = "zsh        ~/.zshrc" },
  { id = HOME .. "/.config/wezterm/wezterm.lua",    label = "wezterm    wezterm.lua" },
  { id = HOME .. "/.config/starship.toml",          label = "starship   starship.toml" },
  { id = HOME .. "/.tmux.conf",                     label = "tmux       ~/.tmux.conf" },
  { id = HOME .. "/.config/fastfetch/config.jsonc", label = "fastfetch  config.jsonc" },
  { id = HOME .. "/.config/fastfetch/logo.txt",     label = "logo       logo.txt (startup drawing)" },
}

-- ── Multiplexer keybindings (leader = CTRL+a, like tmux) ──────────────────────
config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1500 }
config.keys = {
  -- send a literal Ctrl+A to the shell (start-of-line) since the leader took it
  { key = "a", mods = "LEADER", action = act.SendKey({ key = "a", mods = "CTRL" }) },
  -- LEADER+e : pick a config file → open it in $EDITOR in a new tab
  {
    key = "e", mods = "LEADER",
    action = act.InputSelector({
      title = "Open a config file",
      choices = CONFIG_FILES,
      action = wezterm.action_callback(function(win, pane, id, _)
        if id then
          win:perform_action(
            act.SpawnCommandInNewTab({ args = { "/usr/bin/zsh", "-lc", "${EDITOR:-nano} " .. id } }),
            pane
          )
        end
      end),
    }),
  },
  -- LEADER+g : pick a bookmark (from `mark`) → open a NEW TAB there. Read live.
  {
    key = "g", mods = "LEADER",
    action = wezterm.action_callback(function(window, pane)
      local choices = {}
      local f = io.open(HOME .. "/.config/terminal/bookmarks", "r")
      if f then
        for line in f:lines() do
          local name, path = line:match("^([^\t]+)\t(.+)$")
          if name and path then choices[#choices + 1] = { id = path, label = name .. "   " .. path } end
        end
        f:close()
      end
      if #choices == 0 then
        choices = { { id = "", label = "no bookmarks yet — add with:  mark <name> [path]" } }
      end
      window:perform_action(act.InputSelector({
        title = "Jump to bookmark (opens a new tab)",
        choices = choices,
        action = wezterm.action_callback(function(win, p, id, _)
          if id and id ~= "" then
            -- cd into the dir (or the file's parent), then an interactive shell
            local cmd = "cd '" .. id .. "' 2>/dev/null || cd \"$(dirname '" .. id .. "')\"; exec zsh -l"
            win:perform_action(act.SpawnCommandInNewTab({ args = { "/usr/bin/zsh", "-lc", cmd } }), p)
          end
        end),
      }), pane)
    end),
  },
  -- splits (leader): | or v = side-by-side, - or s = stacked
  { key = "|", mods = "LEADER|SHIFT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "v", mods = "LEADER",       action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "-", mods = "LEADER",       action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "s", mods = "LEADER",       action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  -- splits (NO leader, fast): CTRL+SHIFT+D = right, CTRL+SHIFT+E = down
  { key = "d", mods = "CTRL|SHIFT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "e", mods = "CTRL|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  -- pane navigation — ALT+Arrow (no leader, easiest) OR LEADER+hjkl (vim)
  { key = "LeftArrow",  mods = "ALT", action = act.ActivatePaneDirection("Left") },
  { key = "RightArrow", mods = "ALT", action = act.ActivatePaneDirection("Right") },
  { key = "UpArrow",    mods = "ALT", action = act.ActivatePaneDirection("Up") },
  { key = "DownArrow",  mods = "ALT", action = act.ActivatePaneDirection("Down") },
  { key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
  { key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },
  { key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
  { key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
  -- pane resize — ALT+SHIFT+Arrow (no leader) OR LEADER+HJKL
  { key = "LeftArrow",  mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Left", 5 }) },
  { key = "RightArrow", mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Right", 5 }) },
  { key = "UpArrow",    mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Up", 5 }) },
  { key = "DownArrow",  mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Down", 5 }) },
  { key = "H", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Left", 5 }) },
  { key = "J", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Down", 5 }) },
  { key = "K", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Up", 5 }) },
  { key = "L", mods = "LEADER|SHIFT", action = act.AdjustPaneSize({ "Right", 5 }) },
  -- zoom / close
  { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
  { key = "x", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
  -- tabs — switch with CTRL+Tab / CTRL+SHIFT+Tab, or ALT+1..9 (see loop below)
  { key = "c", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
  { key = "Tab",  mods = "CTRL",       action = act.ActivateTabRelative(1) },   -- next tab
  { key = "Tab",  mods = "CTRL|SHIFT", action = act.ActivateTabRelative(-1) },  -- prev tab
  { key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },
  { key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) },
  { key = "w", mods = "LEADER", action = act.ShowTabNavigator },
  -- rename tab (label it with the target / task)
  {
    key = ",", mods = "LEADER",
    action = act.PromptInputLine({
      description = "Rename tab:",
      action = wezterm.action_callback(function(window, _, line)
        if line then window:active_tab():set_title(line) end
      end),
    }),
  },
  -- copy mode + quick font zoom
  { key = "[", mods = "LEADER", action = act.ActivateCopyMode },
  { key = "=", mods = "CTRL",   action = act.IncreaseFontSize },
  { key = "-", mods = "CTRL",   action = act.DecreaseFontSize },
  { key = "0", mods = "CTRL",   action = act.ResetFontSize },
}
-- quick tab switch: ALT+1..9 (no leader) and LEADER+1..9, both jump to tab N
for i = 1, 9 do
  table.insert(config.keys, { key = tostring(i), mods = "ALT",    action = act.ActivateTab(i - 1) })
  table.insert(config.keys, { key = tostring(i), mods = "LEADER", action = act.ActivateTab(i - 1) })
end

return config
