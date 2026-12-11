local awful = require("awful")
local wibox = require("wibox")
local gears = require("gears")
local beautiful = require("beautiful")

local volume = {}

-- Define general variables
local STEP = 5
local MAX_VOLUME = 150
local MIXER_APP = "pavucontrol-qt"
local CLICK_DELAY = 0.25

-- Define theme variables
local FONT = beautiful.widget_key_font
local LABEL_COLOR = beautiful.widget_key_fg
local VALUE_COLOR = beautiful.widget_value_fg

-- Define state variables
local current_volume = 0
local muted = false

local widget = wibox.widget.textbox()

-- Define listener
local state = package.loaded["volume_listener_state"]

if not state then
    state = {
        pid = nil,
        generation = 0
    }

    package.loaded["volume_listener_state"] = state
end

-- Widget style
local function update_widget()

    local label =
        '<span font="' .. FONT ..
        '" foreground="' .. LABEL_COLOR .. '">VOL:</span> '

    if muted then

        widget.markup = label ..
            '<span font="' .. FONT ..
            '" foreground="' .. VALUE_COLOR .. '">MUTE</span>'

    else

        widget.markup = label ..
            '<span font="' .. FONT ..
            '" foreground="' .. VALUE_COLOR .. '">' ..
            current_volume .. '%</span>'

    end
end

-- Obtaining Pulseaudio values
local function refresh(show_notification)

    awful.spawn.easy_async_with_shell(
        "pactl get-sink-volume @DEFAULT_SINK@ && " ..
        "pactl get-sink-mute @DEFAULT_SINK@",

        function(stdout, stderr, reason, exit_code)

            if exit_code ~= 0 then
                return
            end

            local percentage = stdout:match("(%d+)%%")

            if percentage then
                current_volume = tonumber(percentage)
            end

            muted = stdout:match("Mute:%s*yes") ~= nil

            update_widget()

            if show_notification then
                send_notification(
                    "Volume has changed",
                    muted and "MUTE" or current_volume .. "%",
                    1
                )
            end
        end
    )
end

-- Execute volume commands
local function execute(command)

    awful.spawn.easy_async_with_shell(
        command,
        function()
            refresh(true)
        end
    )
end

-- Volume control (mute, increase and decrease)
local function toggle_mute()

    muted = not muted
    update_widget()

    execute("pactl set-sink-mute @DEFAULT_SINK@ toggle")
end

local function increase()
    current_volume = math.min(
        current_volume + STEP,
        MAX_VOLUME
    )

    update_widget()

    execute(
        "pactl set-sink-volume @DEFAULT_SINK@ +" ..
        STEP .. "%"
    )
end

local function decrease()

    current_volume = math.max(
        current_volume - STEP,
        0
    )

    update_widget()

    execute(
        "pactl set-sink-volume @DEFAULT_SINK@ -" ..
        STEP .. "%"
    )
end

-- Single/Double click detection
local click_count = 0
local click_timer = nil

local function left_click()

    click_count = click_count + 1

    if click_count == 1 then

        click_timer = gears.timer.start_new(
            CLICK_DELAY,

            function()

                if click_count == 1 then
                    toggle_mute()
                end

                click_count = 0
                click_timer = nil

                return false
            end
        )

    elseif click_count == 2 then

        if click_timer then
            click_timer:stop()
            click_timer = nil
        end

        click_count = 0

        awful.spawn(MIXER_APP)
    end
end

-- Mouse events function
widget:buttons(gears.table.join(

    awful.button({}, 1, left_click),
    awful.button({}, 4, increase),
    awful.button({}, 5, decrease)

))

-- Persistent listener function
local function listen_events()

    if state.pid then
        return
    end

    state.generation = state.generation + 1

    local generation = state.generation

    local pid = awful.spawn.with_line_callback(
        "pactl subscribe",

        {
            stdout = function(line)

                if state.generation ~= generation then
                    return
                end

                if line:match("on sink") or
                   line:match("on server") then

                    refresh()
                end
            end,

            stderr = function(line)

            end,

            exit = function()

                if state.generation ~= generation then
                    return
                end

                state.pid = nil

                gears.timer.start_new(3, function()

                    if state.generation == generation then
                        listen_events()
                    end

                    return false
                end)
            end
        }
    )

    state.pid = pid
end

-- Initialization
update_widget()
refresh()
listen_events()

-- Public API
volume.widget = widget
volume.refresh = refresh
volume.mute = toggle_mute
volume.increase = increase
volume.decrease = decrease

return volume
