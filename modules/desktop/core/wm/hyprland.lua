---@module 'hl'

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- Use systemd-logind instead of seatd. Without this, Hyprland fails at startup
-- with "[libseat] No backend was able to open a seat" on systems where the
-- seatd service is not running.
hl.env("LIBSEAT_BACKEND", "logind")

hl.config({
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        touchpad = {
            disable_while_typing = false,
            natural_scroll = true,
        },
        sensitivity = 0,
    },
})

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,

        layout = "dwindle",
    },
})

hl.config({
    decoration = {
        rounding = 0,

        blur = { enabled = false, },
        shadow = { enabled = false, },
    },
})

hl.config({ animations = { enabled = false, }, })

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,

        enable_swallow = true,
        swallow_regex = "^(foot)$",
    },
})

pcall(require, "hyprland-colors")

hl.config({
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
})

-- Eight global, persistent workspaces shared by all monitors. Workspaces are
-- not bound to a monitor: a monitor only displays whichever one is focused there.
local WORKSPACE_COUNT = 8

for i = 1, WORKSPACE_COUNT do
    hl.workspace_rule({
        workspace = tostring(i),
        persistent = true,
    })
end

local function is_valid_workspace(id)
    return type(id) == "number" and id >= 1 and id <= WORKSPACE_COUNT
end

-- Hidden empty workspace used to leave a monitor blank when its workspace is
-- moved to another monitor. Each monitor gets its own so multiple monitors can
-- be parked at the same time.
local PARKING_PREFIX = "parking-"

local function parking_workspace_selector(monitor)
    return "name:" .. PARKING_PREFIX .. monitor.name
end

local function is_parking_workspace(workspace)
    return workspace ~= nil
        and workspace.name ~= nil
        and workspace.name:sub(1, #PARKING_PREFIX) == PARKING_PREFIX
end

-- Focus a workspace on the monitor under the cursor. If it is displayed on
-- another monitor, park that monitor on its hidden workspace first so the two
-- active workspaces are not swapped.
local function focus_workspace_on_cursor_monitor(workspace)
    local cursor_monitor = hl.get_monitor_at_cursor() or hl.get_active_monitor()
    if cursor_monitor == nil then
        return
    end

    local source_monitor = nil
    for _, monitor in ipairs(hl.get_monitors()) do
        if monitor.id ~= cursor_monitor.id
            and monitor.active_workspace ~= nil
            and monitor.active_workspace.id == workspace then
            source_monitor = monitor
            break
        end
    end

    local active_monitor = hl.get_active_monitor()
    if active_monitor == nil or active_monitor.id ~= cursor_monitor.id then
        hl.dispatch(hl.dsp.focus({ monitor = cursor_monitor.name }))
    end

    if source_monitor ~= nil then
        local current_source = hl.get_monitor(source_monitor.name)
        if current_source ~= nil then
            current_source:set_workspace(parking_workspace_selector(current_source))
        end
    end

    hl.dispatch(hl.dsp.focus({
        workspace = workspace,
        on_current_monitor = true,
    }))
end

-- Hyprland may open a brand-new workspace when a monitor is plugged in. Show an
-- existing workspace that is not visible elsewhere instead, so no workspace
-- outside 1-8 is ever kept around.
local function show_existing_workspace_on_monitor(monitor)
    if monitor == nil or not monitor.enabled or monitor.is_mirror then
        return
    end

    local current = hl.get_monitor(monitor.name)
    if current == nil then
        return
    end

    local active = current.active_workspace
    if active ~= nil and (is_valid_workspace(active.id) or is_parking_workspace(active)) then
        return
    end

    local visible = {}
    for _, other in ipairs(hl.get_monitors()) do
        if other.id ~= current.id
            and other.active_workspace ~= nil
            and is_valid_workspace(other.active_workspace.id) then
            visible[other.active_workspace.id] = true
        end
    end

    for i = 1, WORKSPACE_COUNT do
        if not visible[i] then
            current:set_workspace(tostring(i))
            return
        end
    end
end

local function handle_workspace_created(workspace)
    if workspace == nil or workspace.special then
        return
    end

    local id = workspace.id
    if type(id) ~= "number" or (id >= 1 and id <= WORKSPACE_COUNT) then
        return
    end

    show_existing_workspace_on_monitor(workspace.monitor)
end

local function reconcile_monitor_workspaces()
    for _, monitor in ipairs(hl.get_monitors()) do
        show_existing_workspace_on_monitor(monitor)
    end
end

hl.on("monitor.added", show_existing_workspace_on_monitor)
hl.on("workspace.created", handle_workspace_created)
hl.on("hyprland.start", reconcile_monitor_workspaces)
hl.on("config.reloaded", reconcile_monitor_workspaces)

hl.bind("SUPER + SHIFT + RETURN", hl.dsp.exec_cmd("foot"))
hl.bind("SUPER + SHIFT + F",      hl.dsp.exec_cmd(os.getenv("BROWSER")))
hl.bind("SUPER + SHIFT + E",      hl.dsp.exec_cmd("foot nvim")) -- E stands for editor
hl.bind("SUPER + O", hl.dsp.exec_cmd("tofi-run | xargs -r setsid -f"))

hl.bind("SUPER + Tab", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))

hl.bind("SUPER + L", hl.dsp.exec_cmd("lock"))

hl.bind("SUPER + SHIFT + C", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + Q", hl.dsp.exit())

hl.bind("SUPER + V", hl.dsp.window.float())
hl.bind("SUPER + C", hl.dsp.window.center())

-- Move focus with SUPER + arrow keys
hl.bind("SUPER + left",  hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + up",    hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + down",  hl.dsp.focus({ direction = "down" }))

-- Move window with mainMod + SHIFT + arrow keys
hl.bind("SUPER + SHIFT + left",  hl.dsp.window.move({ direction = "l" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "r" }))
hl.bind("SUPER + SHIFT + up",    hl.dsp.window.move({ direction = "u" }))
hl.bind("SUPER + SHIFT + down",  hl.dsp.window.move({ direction = "d" }))

for i = 1, WORKSPACE_COUNT do
    local workspace = i

    -- Switch workspaces on the monitor under the cursor
    hl.bind("SUPER + " .. workspace, function()
        focus_workspace_on_cursor_monitor(workspace)
    end)

    -- Move active window to a workspace and follow it there
    hl.bind("SUPER + SHIFT + " .. workspace, hl.dsp.window.move({
        workspace = workspace,
        follow = true,
    }))

    -- Move active window to a workspace without switching to it
    hl.bind("SUPER + CTRL + SHIFT + " .. workspace, hl.dsp.window.move({
        workspace = workspace,
        follow = false,
    }))
end

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Toggle swallowing
hl.bind("SUPER + S", hl.dsp.window.toggle_swallow())

hl.bind("F11", hl.dsp.window.fullscreen())

-- Screenshots
hl.bind("Print",         hl.dsp.exec_cmd("screenshot-select"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("screenshot-full"))

-- System menu
hl.bind("SUPER + Enter", hl.dsp.exec_cmd("system-menu"), { release = true })

-- Monitor layout menu
hl.bind("SUPER + P", hl.dsp.exec_cmd("monitor-menu"))

-- Media keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +10%"), {})
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set -- -10%"), {})
hl.bind("SHIFT + XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 100%"))
hl.bind("SHIFT + XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 0%"))

hl.bind("SUPER + I", hl.plugin.darkwindow.dsp_shade({ shader = "invert" }))

-- Style popups
hl.window_rule({
    match = { tag = "popup", },
    center = true,
    stay_focused = true,
    dim_around = true,
    no_anim = true,
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    match = {
        class = "^$", title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    match = { class = "AmneziaVPN", },
    center = true,
})

-- Magnifier zoom
local ZOOM_STEP = 0.25

---@param offset number
---@return nil
local function zoom(offset)
    local current = hl.get_config("cursor.zoom_factor")
    local new = math.max(1, current + offset)
    hl.config({ cursor = { zoom_factor = new } })
end

local function zoom_reset()
    hl.config({ cursor = { zoom_factor = 1 } })
end

hl.bind("SUPER + 0", zoom_reset)
hl.bind("SUPER + minus", function() zoom(-ZOOM_STEP) end)
hl.bind("SUPER + equal", function() zoom(ZOOM_STEP) end)
