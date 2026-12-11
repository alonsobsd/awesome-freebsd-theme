local awful = require("awful")
local gears = require("gears")

local volume = require("widgets/vol")
local brightness = require("widgets/brightness")

local customkeys = gears.table.join(
    awful.key({}, "XF86AudioRaiseVolume",
    function()
      volume.increase()
    end,
    { description = "Raise volume", group = "multimedia" }),

    awful.key({}, "XF86AudioLowerVolume",
    function()
      volume.decrease()
    end,
    { description = "Lower volume", group = "multimedia" }),

    awful.key({}, "XF86AudioMute",
    function()
      volume.mute()
    end,
    { description = "Mute volume", group = "multimedia" }),

    awful.key({}, "XF86AudioNext",
    function()
      awful.spawn("playerctl --all-players next")
    end,
    { description = "Audio next", group = "multimedia" }),

    awful.key({}, "XF86AudioPrev",
    function()
      awful.spawn("playerctl --all-players previous")
    end,
    { description = "Audio previous", group = "multimedia" }),

    awful.key({}, "XF86AudioPlay",
    function()
      awful.spawn("playerctl --all-players play-pause")
    end,
    { description = "Play or pause multimedia", group = "multimedia" }),

    awful.key({}, "XF86MonBrightnessUp",
    function()
        brightness.up()
    end,
    { description = "increase brightness", group = "hardware" }),

    awful.key({}, "XF86MonBrightnessDown",
    function()
      brightness.down()
    end,
    { description = "decrease brightness", group = "hardware" }),

    awful.key({}, "XF86Tools",
    function()
      awful.spawn("audacious")
    end,
    { description = "Audio player", group = "multimedia" }),

    awful.key({}, "Print",
    function()
      awful.spawn("screengrab -r")
    end,
    { description = "Screenshot area", group = "graphics" }),

    awful.key({ modkey, "Shift"}, "l",
    function ()
      awful.spawn("/usr/local/sbin/i3lock-wrapper")
    end,
    { description = "lock screen", group = "desktop" }),

    awful.key({ modkey, "Shift"}, "d",
    function ()
      awful.spawn("rofi -show drun -show-icons -icon-theme Papirus")
    end,
    { description = "application launcher", group = "launcher" }),

    awful.key({ "Mod1" }, "Tab",
    function ()
      awful.spawn("rofi -show window -show-icons -icon-theme Papirus")
    end,
    { description = "application selector", group = "launcher" }),

    awful.key({ modkey, "Shift"}, "r",
    function ()
      awful.spawn("rofi -show run -show-icons -icon-theme Papirus")
    end,
    { description = "command launcher", group = "launcher" })
)

return customkeys
