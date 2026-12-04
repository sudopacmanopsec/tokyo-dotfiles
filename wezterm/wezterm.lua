local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Shell & Term
config.default_prog = { "/usr/bin/zsh" }
config.term = "xterm-256color"

-- Font & Padding
config.font = wezterm.font("Iosevka Nerd Font Propo")
config.font_size = 13.0
config.window_padding = {
    left = 14,
    right = 14,
    top = 14,
    bottom = 0,
}

-- Faster startup on Linux/Wayland (skips heavy Vulkan/WebGPU init)
config.front_end = "OpenGL"
config.warn_about_missing_glyphs = false

-- Cursor & Mouse
config.default_cursor_style = "SteadyBar"
config.hide_mouse_cursor_when_typing = true

-- Borderless Window & Flat Retro Tab Bar
config.window_decorations = "NONE"
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 32

-- Never prompt or warn when closing tabs or WezTerm windows
config.window_close_confirmation = "NeverPrompt"

-- Normal Left-Click Drag always selects line-wrapped text (even inside tmux/zellij mouse mode)
config.mouse_bindings = {
    {
        event = { Down = { streak = 1, button = "Left" } },
        mods = "NONE",
        mouse_reporting = true,
        action = wezterm.action.SelectTextAtMouseCursor("Cell"),
    },
    {
        event = { Drag = { streak = 1, button = "Left" } },
        mods = "NONE",
        mouse_reporting = true,
        action = wezterm.action.ExtendSelectionToMouseCursor("Cell"),
    },
    {
        event = { Up = { streak = 1, button = "Left" } },
        mods = "NONE",
        mouse_reporting = true,
        action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
    },
}


-- Theme & Tab Bar Colors (Tokyo Night) & Misc Tab Bar stuff
config.enable_tab_bar = true
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = false

config.color_scheme = "Tokyo Night"
config.colors = {
    tab_bar = {
        background = "#16161e",
        active_tab = {
            bg_color = "#292e42",
            fg_color = "#c0caf5",
            intensity = "Bold",
        },
        inactive_tab = {
            bg_color = "#16161e",
            fg_color = "#565f89",
        },
        inactive_tab_hover = {
            bg_color = "#1f2335",
            fg_color = "#a9b1d6",
        },
    },
}

-- Format tabs like " 1 zsh " / " 2 zsh "
wezterm.on("format-tab-title", function(tab)
    local index = tab.tab_index + 1
    local title = tab.active_pane.title
    local proc = tab.active_pane.foreground_process_name
    if proc and proc ~= "" then
        title = proc:gsub("(.*[/\\])(.*)", "%2")
    end
    return {
        { Text = string.format(" %d %s ", index, title) },
    }
end)

-- Right status pills: Blue (#7aa2f7) normally, Purple (#bb9af7) when Leader is active
wezterm.on("update-right-status", function(window, pane)
    local accent = window:leader_is_active() and "#bb9af7" or "#7aa2f7"
    local proc = pane:get_foreground_process_name() or "zsh"
    proc = proc:gsub("(.*[/\\])(.*)", "%2")
    local workspace = window:active_workspace()

    window:set_right_status(wezterm.format({
        { Background = { Color = accent } },
        { Foreground = { Color = "#15161e" } },
        { Text = " " },
        { Background = { Color = "#292e42" } },
        { Foreground = { Color = "#c0caf5" } },
        { Text = " " .. proc .. " " },
        { Background = { Color = "#7dcfff" } },
        { Foreground = { Color = "#15161e" } },
        { Text = " " },
        { Background = { Color = "#292e42" } },
        { Foreground = { Color = "#c0caf5" } },
        { Text = " " .. workspace .. " " },
    }))
end)

wezterm.on("update-status", function(window, pane)
    local overrides = window:get_config_overrides() or {}
    local proc = pane:get_foreground_process_name() or ""
    local in_mux = proc:find("tmux") ~= nil or proc:find("zellij") ~= nil

    if in_mux and not overrides.window_padding then
        overrides.window_padding = {
            left = 14,
            right = 14,
            top = 0,
            bottom = 14,
        }
        window:set_config_overrides(overrides)
    elseif not in_mux and overrides.window_padding then
        overrides.window_padding = nil
        window:set_config_overrides(overrides)
    end
end)

-- Prefix / Leader Key (Alt+Space so Ctrl+Space stays free for tmux)
config.leader = { key = "Space", mods = "ALT", timeout_milliseconds = 1500 }

-- Keybindings
config.keys = {
    -- Browser-style tab bindings via Leader
    {
        key = "t",
        mods = "LEADER|CTRL",
        action = wezterm.action.SpawnTab("CurrentPaneDomain"),
    },
    {
        key = "y",
        mods = "LEADER",
        action = wezterm.action_callback(function(window, pane)
            local dims = pane:get_dimensions()
            local txt = pane:get_lines_as_text(dims.viewport_rows)
            window:copy_to_clipboard(txt, "ClipboardAndPrimarySelection")
        end),
    },

    {
        key = "w",
        mods = "LEADER|CTRL",
        action = wezterm.action.CloseCurrentTab({ confirm = false }),
    },
    -- Vertical interactive tab list overlay
    {
        key = "Tab",
        mods = "LEADER",
        action = wezterm.action.ShowTabNavigator,
    },

    -- Existing CSI-u text bindings
    {
        key = "W",
        mods = "CTRL|SHIFT",
        action = wezterm.action.SendString("\x1b[119;6u"),
    },
    {
        key = "B",
        mods = "CTRL|SHIFT",
        action = wezterm.action.SendString("\x1b[98;6u"),
    },
    {
        key = "E",
        mods = "CTRL|SHIFT",
        action = wezterm.action.SendString("\x1b[101;6u"),
    },
}

-- Leader + 1-9 to switch tabs (0-indexed internally)
for i = 1, 9 do
    table.insert(config.keys, {
        key = tostring(i),
        mods = "LEADER",
        action = wezterm.action.ActivateTab(i - 1),
    })
end

return config
