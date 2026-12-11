local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")

local FONT = beautiful.widget_key_font
local LABEL_COLOR = beautiful.widget_key_fg
local VALUE_COLOR = beautiful.widget_value_fg

local previous_total = nil
local previous_idle = nil

local function cpu_markup(value)
    return string.format(
        '<span foreground="%s">CPU:</span> ' ..
        '<span foreground="%s">%s</span>',
        LABEL_COLOR,
        VALUE_COLOR,
        value
    )
end

local cpu_widget = wibox.widget {
    markup = cpu_markup("--%"),
    font = FONT,
    widget = wibox.widget.textbox,
}

awful.widget.watch(
    "sysctl -n kern.cp_time",
    cpu_polling_interval,
    function(widget, stdout)

        local values = {}

        for value in stdout:gmatch("%d+") do
            table.insert(values, tonumber(value))
        end

        if #values < 5 then
            widget.markup = cpu_markup(" N/A")
            return
        end

        local total = 0

        for _, value in ipairs(values) do
            total = total + value
        end

        local idle = values[5]

        if previous_total then

            local delta_total = total - previous_total
            local delta_idle = idle - previous_idle

            if delta_total > 0 then

                local usage = 100 * (
                    1 - delta_idle / delta_total
                )

                usage = math.max(0, math.min(100, usage))

                widget.markup = cpu_markup(
                    string.format(" %.0f%%", usage)
                )
            end
        end

        previous_total = total
        previous_idle = idle
    end,
    cpu_widget
)

return cpu_widget