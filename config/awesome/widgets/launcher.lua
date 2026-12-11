local awful = require("awful")
local wibox = require("wibox")
local gears = require("gears")
local beautiful = require("beautiful")

local launcher = {}

local apps = {
    {
        name = "Brave",
        command = "brave",
        icon = "/usr/local/share/icons/Papirus/48x48/apps/brave-browser.svg"
    },
    {
        name = "Lazarus",
        command = "lazarus",
        icon = "/usr/local/share/icons/Papirus/48x48/apps/lazarus.svg"
    },
    {
        name = "Thunderbird",
        command = "thunderbird",
        icon = "/usr/local/share/icons/Papirus/48x48/apps/thunderbird.svg"
    },
    {
        name = "Telegram",
        command = "Telegram",
        icon = "/usr/local/share/icons/Papirus/48x48/apps/telegram.svg"
    },
    {
        name = "Bhyvemgr",
        command = "bhyvemgr",
        icon = "/usr/local/share/icons/hicolor/scalable/apps/bhyvemgr.svg"
    },
}

launcher.widget = wibox.widget {
    spacing = 1,
    layout = wibox.layout.fixed.horizontal
}

for _, app in ipairs(apps) do

    local icon = wibox.widget {
        {
            {
                image = app.icon,
                resize = true,
                widget = wibox.widget.imagebox
            },
            margins = 3,
            widget = wibox.container.margin
        },
        shape = gears.shape.rounded_rect,
        widget = wibox.container.background
    }

    -- Hover
    icon:connect_signal("mouse::enter", function()
        icon.bg = beautiful.bg_focus
    end)

    icon:connect_signal("mouse::leave", function()
        icon.bg = beautiful.bg_normal
    end)

    -- Click
    icon:buttons(gears.table.join(
        awful.button({}, 1, function()
            awful.spawn(app.command)
        end)
    ))

    launcher.widget:add(icon)
end

return launcher
