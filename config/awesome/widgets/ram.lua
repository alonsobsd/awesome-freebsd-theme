local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")

local FONT = beautiful.widget_key_font
local LABEL_COLOR = beautiful.widget_key_fg
local VALUE_COLOR = beautiful.widget_value_fg

local function ram_markup(value)
    return string.format(
        '<span foreground="%s">RAM:</span> ' ..
        '<span foreground="%s">%s</span>',
        LABEL_COLOR,
        VALUE_COLOR,
        value
    )
end

local ram_widget = wibox.widget {
    markup = ram_markup("--"),
    font = FONT,
    widget = wibox.widget.textbox,
}

awful.widget.watch(
    "sysctl -n hw.pagesize vm.stats.vm.v_page_count " ..
    "vm.stats.vm.v_free_count vm.stats.vm.v_inactive_count",
    ram_polling_interval,
    function(widget, stdout, stderr, exitreason, exitcode)

        if exitcode ~= 0 then
            widget.markup = ram_markup("N/A")
            return
        end

        local values = {}

        for value in stdout:gmatch("%d+") do
            table.insert(values, tonumber(value))
        end

        if #values < 4 then
            widget.markup = ram_markup("N/A")
            return
        end

        local page_size = values[1]
        local total_pages = values[2]
        local free_pages = values[3]
        local inactive_pages = values[4]

        local total = total_pages * page_size

        local free = (free_pages + inactive_pages) * page_size

        local used = total - free

        local percentage = (used / total) * 100

        local used_gb = used / (1024 ^ 3)
        local total_gb = total / (1024 ^ 3)

        widget.markup = ram_markup(
            string.format(
                "%.1f/%.1f GB (%.0f%%)",
                used_gb,
                total_gb,
                percentage
            )
        )
    end,
    ram_widget
)

return ram_widget