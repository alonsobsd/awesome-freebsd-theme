local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")

local FONT = beautiful.widget_key_font
local LABEL_COLOR = beautiful.widget_key_fg
local VALUE_COLOR = beautiful.widget_value_fg

local function battery_markup(value)
    return string.format(
        '<span foreground="%s">BAT:</span> ' ..
        '<span foreground="%s">%s</span>',
        LABEL_COLOR,
        VALUE_COLOR,
        value
    )
end

local battery_widget = wibox.widget {
    markup = battery_markup("--%"),
    font = FONT,
    widget = wibox.widget.textbox,
}

awful.widget.watch(
    "sysctl -n hw.acpi.battery.life",
    battery_polling_interval,
    function(widget, stdout, stderr, exitreason, exitcode)
        local battery = tonumber(stdout)

        if exitreason == "exit"
            and exitcode == 0
            and battery
            and battery >= 0
            and battery <= 100 then

            if battery < battery_percentage_alert then
                 send_notification(
                    "The battery level is low",
                    battery .. "%",
                    2
                )
            end

            widget.markup = battery_markup(battery .. "%")
        else
            widget.markup = battery_markup("N/A")
        end
    end,
    battery_widget
)

return battery_widget
