-- If LuaRocks is installed, make sure that packages installed through it are
-- found (e.g. lgi). If LuaRocks is not installed, do nothing.
pcall(require, "luarocks.loader")

-- Standard awesome library
local gears = require("gears")
local awful = require("awful")
require("awful.autofocus")
-- Widget and layout library
local wibox = require("wibox")
-- Theme handling library
local beautiful = require("beautiful")
-- Notification library
local naughty = require("naughty")
local menubar = require("menubar")
local hotkeys_popup = require("awful.hotkeys_popup")
-- Enable hotkeys help widget for VIM and other apps
-- when client with a matching name is opened:
require("awful.hotkeys_popup.keys")

local config_dir = gears.filesystem.get_configuration_dir()

-- {{{ Error handling
-- Check if awesome encountered an error during startup and fell back to
-- another config (This code will only ever execute for the fallback config)
if awesome.startup_errors then
    naughty.notify({ preset = naughty.config.presets.critical,
                     title = "Oops, there were errors during startup!",
                     text = awesome.startup_errors })
end

-- Close window management by awesome before of close session
local function quit_session()
    local pending = 0
    local quitting = false

    local function check_clients()
        if pending == 0 and not quitting then
            quitting = true
            awesome.quit()
        end
    end

    local clients = client.get()

    for _, c in ipairs(clients) do
        if c.valid then
            pending = pending + 1

            c:connect_signal("unmanage", function()
                pending = pending - 1
                check_clients()
            end)

            c:kill()
        end
    end

    check_clients()

    -- Max wait time: 10 seconds
    gears.timer.start_new(10, function()
        if not quitting then
            quitting = true
            awesome.quit()
        end
        return false
    end)
end

-- Handle runtime errors after startup
do
    local in_error = false
    awesome.connect_signal("debug::error", function (err)
        -- Make sure we don't go into an endless error loop
        if in_error then return end
        in_error = true

        naughty.notify({ preset = naughty.config.presets.critical,
                         title = "Oops, an error happened!",
                         text = tostring(err) })
        in_error = false
    end)
end
-- }}}

-- {{{ Variable definitions
keyboard_layout = "us"
keyboard_variant = "altgr-intl"

modkey = "Mod4"

battery_polling_interval = 30
battery_percentage_alert = 18
cpu_polling_interval = 3
ram_polling_interval = 5

video_output = "DP-1"
video_mode = "2560x1440"
video_rate = "120"

volume_mixer = "pavucontrol-qt"

terminal = "qterminal"
theme = "freebsd/theme.lua"

beautiful.init(gears.filesystem.get_themes_dir() .. theme)
beautiful.useless_gap = 10
beautiful.wallpaper = gears.filesystem.get_themes_dir() .. "freebsd/wallpapers/freebsd-dark-" .. video_mode .. ".png"
beautiful.freebsd_icon = gears.filesystem.get_themes_dir() .. "freebsd/icons/freebsd-red.svg"

-- {{ Black logo
-- beautiful.freebsd_icon = gears.filesystem.get_themes_dir() .. "freebsd/icons/freebsd-black.svg"
-- beautiful.launcher_bg        = "#DCDCD0"
-- beautiful.launcher_fg        = "#3F3F3F"
-- {{ White logo
-- beautiful.freebsd_icon = gears.filesystem.get_themes_dir() .. "freebsd/icons/freebsd-white.svg"
-- beautiful.launcher_bg        = "#3F3F3F"
-- beautiful.launcher_fg        = "#DCDCD0"

-- {{{ Notify window and function
naughty.config.defaults.timeout = 5
naughty.config.defaults.margin = 12
naughty.config.defaults.position = "top_right"
naughty.config.defaults.bg = beautiful.launcher_bg
naughty.config.defaults.fg = beautiful.launcher_fg
naughty.config.defaults.border_width = 1
naughty.config.defaults.border_color = beautiful.launcher_fg
naughty.config.defaults.opacity = 0.95
naughty.config.defaults.font = beautiful.titlebar_text_font

function send_notification(title, message, timeout)
    timeout = timeout or 2
    naughty.notify({
        title = title,
        text = message,
        timeout = timeout,
    })
end
-- }}}

-- {{{ Load custom widgets
local volume = require("widgets.vol")
local cpu_widget = require("widgets.cpu")
local ram_widget = require("widgets.ram")
-- local battery_widget = require("widgets.battery")
local brightness = require("widgets.brightness")
local launcher = require("widgets.launcher")
local customkeys = require("keys.custom")
-- }}}

-- This is used later as the default terminal and editor to run.
editor = os.getenv("EDITOR") or "ee"
editor_cmd = terminal .. " -e " .. editor

-- Table of layouts to cover with awful.layout.inc, order matters.
awful.layout.layouts = {
    awful.layout.suit.floating,
    awful.layout.suit.tile,
    awful.layout.suit.tile.left,
    awful.layout.suit.tile.bottom,
    awful.layout.suit.tile.top,
    awful.layout.suit.fair,
    awful.layout.suit.fair.horizontal,
    awful.layout.suit.spiral,
    awful.layout.suit.spiral.dwindle,
    awful.layout.suit.max,
    awful.layout.suit.max.fullscreen,
    awful.layout.suit.magnifier,
    awful.layout.suit.corner.nw,
    -- awful.layout.suit.corner.ne,
    -- awful.layout.suit.corner.sw,
    -- awful.layout.suit.corner.se,
}
-- }}}

-- {{{ Autostart apps
awful.spawn.with_shell("setxkbmap -layout ".. keyboard_layout .." -variant ".. keyboard_variant)
awful.spawn.with_shell("xrandr --output ".. video_output .."--mode ".. video_mode .."--rate ".. video_rate)
awful.spawn.once("picom")
-- }}}

-- {{{ Menu
-- Create a main menu
myawesomemenu = {
   { "hotkeys", function() hotkeys_popup.show_help(nil, awful.screen.focused()) end },
   { "manual", terminal .. " -e man awesome" },
   { "edit config", editor_cmd .. " " .. awesome.conffile },
   { "restart", awesome.restart },
   { "quit", quit_session },
}

mymainmenu = awful.menu({ items = { { "awesome", myawesomemenu, beautiful.awesome_icon },
                                    { "open terminal", terminal }
                                  },
    theme = {
        font = beautiful.mainmenu_font,
        height = beautiful.mainmenu_height,
        width = beautiful.mainmenu_width
    }
})

-- Logo and OS name
mylauncher = wibox.widget {
    {
        {
            {
                image = beautiful.freebsd_icon,
                resize = true,
                widget = wibox.widget.imagebox,
            },
            left = beautiful.launcher_icon_left,
            widget = wibox.container.margin,
        },
        {
            {
                text = beautiful.launcher_text,
                font = beautiful.launcher_font,
                widget = wibox.widget.textbox,
            },
            left = beautiful.launcher_text_left,
            right = beautiful.launcher_text_right,
            widget = wibox.container.margin,
        },
        layout = wibox.layout.fixed.horizontal,
    },
    fg = beautiful.launcher_fg,
    bg = beautiful.launcher_bg,
    widget = wibox.container.background,
}

-- Menubar configuration
menubar.utils.terminal = terminal -- Set the terminal for applications that require it
-- }}}

-- Keyboard map label
mykeyboardlayout = awful.widget.keyboardlayout()
mykeyboardlayout.widget.font = beautiful.keyboard_font

mykeyboardlayout = wibox.widget {
    mykeyboardlayout,
    fg = beautiful.keyboard_fg,
    widget = wibox.container.background
}

-- Create a textclock widget to show date/time
local mytextclock = wibox.widget.textclock('<span font="'.. beautiful.widget_key_font ..'" foreground="'.. beautiful.widget_key_fg ..'">%d %b %Y </span><span font="'.. beautiful.widget_value_font ..'" foreground="'.. beautiful.widget_value_fg ..'">%H:%M %Z</span>')

-- {{{ Wibar
-- Create a wibox for each screen and add it
local taglist_buttons = gears.table.join(
                    awful.button({ }, 1, function(t) t:view_only() end),
                    awful.button({ modkey }, 1, function(t)
                                              if client.focus then
                                                  client.focus:move_to_tag(t)
                                              end
                                          end),
                    awful.button({ }, 3, awful.tag.viewtoggle),
                    awful.button({ modkey }, 3, function(t)
                                              if client.focus then
                                                  client.focus:toggle_tag(t)
                                              end
                                          end),
                    awful.button({ }, 4, function(t) awful.tag.viewnext(t.screen) end),
                    awful.button({ }, 5, function(t) awful.tag.viewprev(t.screen) end)
                )

local tasklist_buttons = gears.table.join(
                     awful.button({ }, 1, function (c)
                                              if c == client.focus then
                                                  c.minimized = true
                                              else
                                                  c:emit_signal(
                                                      "request::activate",
                                                      "tasklist",
                                                      {raise = true}
                                                  )
                                              end
                                          end),
                     awful.button({ }, 3, function()
                                              awful.menu.client_list({ theme = { width = 250 } })
                                          end),
                     awful.button({ }, 4, function ()
                                              awful.client.focus.byidx(1)
                                          end),
                     awful.button({ }, 5, function ()
                                              awful.client.focus.byidx(-1)
                                          end))

local function set_wallpaper(s)
    -- Wallpaper
    if beautiful.wallpaper then
        local wallpaper = beautiful.wallpaper
        -- If wallpaper is a function, call it with the screen
        if type(wallpaper) == "function" then
            wallpaper = wallpaper(s)
        end
        gears.wallpaper.maximized(wallpaper, s, true)
    end
end

-- Kill pactl subscribe when awesome is reloading
local function cleanup_volume()
    awful.spawn.with_shell("pkill -x -f 'pactl subscribe'")
end

-- Re-set wallpaper when a screen's geometry changes (e.g. different resolution)
screen.connect_signal("property::geometry", set_wallpaper)

awful.screen.connect_for_each_screen(function(s)
    -- Wallpaper
    set_wallpaper(s)

    -- Each screen has its own tag table.
    awful.tag({ " 1 ", " 2 ", " 3 "}, s, awful.layout.layouts[1])

    -- Padding for each maximized window
    s.padding = {
        left = 10,
        right = 10,
        top = 10,
        bottom = 10
    }

    -- Create a promptbox for each screen
    s.mypromptbox = awful.widget.prompt()
    -- Create an imagebox widget which will contain an icon indicating which layout we're using.
    -- We need one layoutbox per screen.
    s.mylayoutbox = awful.widget.layoutbox(s)
    s.mylayoutbox:buttons(gears.table.join(
                           awful.button({ }, 1, function () awful.layout.inc( 1) end),
                           awful.button({ }, 3, function () awful.layout.inc(-1) end),
                           awful.button({ }, 4, function () awful.layout.inc( 1) end),
                           awful.button({ }, 5, function () awful.layout.inc(-1) end)))
    -- Create a taglist widget
    s.mytaglist = awful.widget.taglist {
        screen  = s,
        filter  = awful.widget.taglist.filter.all,
        buttons = taglist_buttons,
        style = { font = beautiful.taglist_font }
    }

    -- Create a tasklist widget
    s.mytasklist = awful.widget.tasklist {
        screen  = s,
        filter = function(c, s)
            return awful.widget.tasklist.filter.currenttags(c, s)
                and not c.skip_taskbar
                and c.type ~= "utility"
                and c.type ~= "tooltip"
                and c.type ~= "popup_menu"
                and c.type ~= "dropdown_menu"
                and c.type ~= "combo"
        end,
    --    filter  = awful.widget.tasklist.filter.currenttags,
        buttons = tasklist_buttons,
        style = { font = beautiful.tasklist_font }
    }

    -- Create the wibox
    s.mywibox = awful.wibar({ position = "top", screen = s, height = 28 })

    -- System tray
    local mysystray = wibox.widget.systray()
    mysystray:set_base_size(20)

    local systray = wibox.widget {
      {
        mysystray,
        widget = wibox.container.place,
        halign = "center",
        valign = "center"
      },
      left = 5,
      right = 5,
      widget = wibox.container.margin
    }

    -- Add widgets to the wibox
    s.mywibox:setup {
        layout = wibox.layout.align.horizontal,
        { -- Left widgets
            layout = wibox.layout.fixed.horizontal,
            mylauncher,
            s.mytaglist,
            launcher.widget,
            s.mypromptbox,
        },
        s.mytasklist, -- Middle widget
        { -- Right widgets
            layout = wibox.layout.fixed.horizontal,
            spacing = 10,
            mykeyboardlayout,
            systray,
            ram_widget,
            cpu_widget,
            volume.widget,
--            battery_widget,
            mytextclock,
            s.mylayoutbox,
        },
    }
end)
-- }}}

-- {{{ Mouse bindings
root.buttons(gears.table.join(
    awful.button({ }, 3, function () mymainmenu:toggle() end),
    awful.button({ }, 4, awful.tag.viewnext),
    awful.button({ }, 5, awful.tag.viewprev)
))
-- }}}

-- {{{ Key bindings
globalkeys = gears.table.join(
    awful.key({ modkey,           }, "s",      hotkeys_popup.show_help,
              {description="show help", group="awesome"}),
    awful.key({ modkey,           }, "Left",   awful.tag.viewprev,
              {description = "view previous", group = "tag"}),
    awful.key({ modkey,           }, "Right",  awful.tag.viewnext,
              {description = "view next", group = "tag"}),
    awful.key({ modkey,           }, "Escape", awful.tag.history.restore,
              {description = "go back", group = "tag"}),
    awful.key({ modkey,           }, "j",
        function ()
            awful.client.focus.byidx( 1)
        end,
        {description = "focus next by index", group = "client"}
    ),
    awful.key({ modkey,           }, "k",
        function ()
            awful.client.focus.byidx(-1)
        end,
        {description = "focus previous by index", group = "client"}
    ),
    awful.key({ modkey,           }, "w", function () mymainmenu:show() end,
              {description = "show main menu", group = "awesome"}),

    -- Layout manipulation
    awful.key({ modkey, "Shift"   }, "j", function () awful.client.swap.byidx(  1)    end,
              {description = "swap with next client by index", group = "client"}),
    awful.key({ modkey, "Shift"   }, "k", function () awful.client.swap.byidx( -1)    end,
              {description = "swap with previous client by index", group = "client"}),
    awful.key({ modkey, "Control" }, "j", function () awful.screen.focus_relative( 1) end,
              {description = "focus the next screen", group = "screen"}),
    awful.key({ modkey, "Control" }, "k", function () awful.screen.focus_relative(-1) end,
              {description = "focus the previous screen", group = "screen"}),
    awful.key({ modkey,           }, "u", awful.client.urgent.jumpto,
              {description = "jump to urgent client", group = "client"}),
    awful.key({ modkey,           }, "Tab",
        function ()
            awful.client.focus.history.previous()
            if client.focus then
                client.focus:raise()
            end
        end,
        {description = "go back", group = "client"}),

    -- Standard program
    awful.key({ modkey,           }, "Return", function () awful.spawn(terminal) end,
              {description = "open a terminal", group = "launcher"}),
    awful.key({ modkey, "Control" }, "r", awesome.restart,
              {description = "reload awesome", group = "awesome"}),
    awful.key({ modkey, "Shift"   }, "q", quit_session,
              {description = "quit awesome", group = "awesome"}),
    awful.key({ modkey,           }, "l",     function () awful.tag.incmwfact( 0.05)          end,
              {description = "increase master width factor", group = "layout"}),
    awful.key({ modkey,           }, "h",     function () awful.tag.incmwfact(-0.05)          end,
              {description = "decrease master width factor", group = "layout"}),
    awful.key({ modkey, "Shift"   }, "h",     function () awful.tag.incnmaster( 1, nil, true) end,
              {description = "increase the number of master clients", group = "layout"}),
    awful.key({ modkey, "Shift"   }, "l",     function () awful.tag.incnmaster(-1, nil, true) end,
              {description = "decrease the number of master clients", group = "layout"}),
    awful.key({ modkey, "Control" }, "h",     function () awful.tag.incncol( 1, nil, true)    end,
              {description = "increase the number of columns", group = "layout"}),
    awful.key({ modkey, "Control" }, "l",     function () awful.tag.incncol(-1, nil, true)    end,
              {description = "decrease the number of columns", group = "layout"}),
    awful.key({ modkey,           }, "space", function () awful.layout.inc( 1)                end,
              {description = "select next", group = "layout"}),
    awful.key({ modkey, "Shift"   }, "space", function () awful.layout.inc(-1)                end,
              {description = "select previous", group = "layout"}),

    awful.key({ modkey, "Control" }, "n",
              function ()
                  local c = awful.client.restore()
                  -- Focus restored client
                  if c then
                    c:emit_signal(
                        "request::activate", "key.unminimize", {raise = true}
                    )
                  end
              end,
              {description = "restore minimized", group = "client"}),

    -- Prompt
    awful.key({ modkey },            "r",     function () awful.screen.focused().mypromptbox:run() end,
              {description = "run prompt", group = "launcher"}),

    awful.key({ modkey }, "x",
              function ()
                  awful.prompt.run {
                    prompt       = "Run Lua code: ",
                    textbox      = awful.screen.focused().mypromptbox.widget,
                    exe_callback = awful.util.eval,
                    history_path = awful.util.get_cache_dir() .. "/history_eval"
                  }
              end,
              {description = "lua execute prompt", group = "awesome"}),
    -- Menubar
    awful.key({ modkey }, "p", function() menubar.show() end,
              {description = "show the menubar", group = "launcher"}),
    customkeys
)

clientkeys = gears.table.join(
    awful.key({ modkey,           }, "f",
        function (c)
            c.fullscreen = not c.fullscreen
            c:raise()
        end,
        {description = "toggle fullscreen", group = "client"}),
    awful.key({ modkey, "Shift"   }, "c",      function (c) c:kill()                         end,
              {description = "close", group = "client"}),
    awful.key({ modkey, "Control" }, "space",  awful.client.floating.toggle                     ,
              {description = "toggle floating", group = "client"}),
    awful.key({ modkey, "Control" }, "Return", function (c) c:swap(awful.client.getmaster()) end,
              {description = "move to master", group = "client"}),
    awful.key({ modkey,           }, "o",      function (c) c:move_to_screen()               end,
              {description = "move to screen", group = "client"}),
    awful.key({ modkey,           }, "t",      function (c) c.ontop = not c.ontop            end,
              {description = "toggle keep on top", group = "client"}),
    awful.key({ modkey,           }, "n",
        function (c)
            -- The client currently has the input focus, so it cannot be
            -- minimized, since minimized clients can't have the focus.
            c.minimized = true
        end ,
        {description = "minimize", group = "client"}),
    awful.key({ modkey,           }, "m",
        function (c)
            c.maximized = not c.maximized
            c:raise()
        end ,
        {description = "(un)maximize", group = "client"}),
    awful.key({ modkey, "Control" }, "m",
        function (c)
            c.maximized_vertical = not c.maximized_vertical
            c:raise()
        end ,
        {description = "(un)maximize vertically", group = "client"}),
    awful.key({ modkey, "Shift"   }, "m",
        function (c)
            c.maximized_horizontal = not c.maximized_horizontal
            c:raise()
        end ,
        {description = "(un)maximize horizontally", group = "client"})
)

-- Bind all key numbers to tags.
-- Be careful: we use keycodes to make it work on any keyboard layout.
-- This should map on the top row of your keyboard, usually 1 to 9.
for i = 1, 9 do
    globalkeys = gears.table.join(globalkeys,
        -- View tag only.
        awful.key({ modkey }, "#" .. i + 9,
                  function ()
                        local screen = awful.screen.focused()
                        local tag = screen.tags[i]
                        if tag then
                           tag:view_only()
                        end
                  end,
                  {description = "view tag #"..i, group = "tag"}),
        -- Toggle tag display.
        awful.key({ modkey, "Control" }, "#" .. i + 9,
                  function ()
                      local screen = awful.screen.focused()
                      local tag = screen.tags[i]
                      if tag then
                         awful.tag.viewtoggle(tag)
                      end
                  end,
                  {description = "toggle tag #" .. i, group = "tag"}),
        -- Move client to tag.
        awful.key({ modkey, "Shift" }, "#" .. i + 9,
                  function ()
                      if client.focus then
                          local tag = client.focus.screen.tags[i]
                          if tag then
                              client.focus:move_to_tag(tag)
                          end
                     end
                  end,
                  {description = "move focused client to tag #"..i, group = "tag"}),
        -- Toggle tag on focused client.
        awful.key({ modkey, "Control", "Shift" }, "#" .. i + 9,
                  function ()
                      if client.focus then
                          local tag = client.focus.screen.tags[i]
                          if tag then
                              client.focus:toggle_tag(tag)
                          end
                      end
                  end,
                  {description = "toggle focused client on tag #" .. i, group = "tag"})
    )
end

clientbuttons = gears.table.join(
    awful.button({ }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
    end),
    awful.button({ modkey }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.move(c)
    end),
    awful.button({ modkey }, 3, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.resize(c)
    end)
)

-- Set keys
root.keys(globalkeys)
-- }}}

-- {{{ Rules
-- Rules to apply to new clients (through the "manage" signal).
awful.rules.rules = {

    -- All clients
    {
        rule = {},
        properties = {
            border_width = beautiful.border_width,
            border_color = beautiful.border_normal,
            focus = awful.client.focus.filter,
            raise = true,
            keys = clientkeys,
            buttons = clientbuttons,
            screen = awful.screen.preferred,
            maximized = false,
            fullscreen = false,
            floating = true,
        },
    },

    -- Floating clients
    {
        rule_any = {
            instance = {
                "DTA",
                "copyq",
                "pinentry",
            },
            class = {
                "Arandr",
                "Blueman-manager",
                "Gpick",
                "Kruler",
                "MessageWin",
                "Sxiv",
                "Tor Browser",
                "project1",
                "veromix",
                "xtightvncviewer",
            },
            name = {
                "Event Tester",
            },
            role = {
                "AlarmWindow",
                "ConfigManager",
                "pop-up",
            },
        },
        properties = {
            floating = true,
        },
    },

    -- Titlebars
    {
        rule_any = {
            type = { "normal", "dialog" },
        },
        properties = {
            titlebars_enabled = true,
        },
    },

    {
        -- Enemy Territory: etl.exe : Open to fullscreen without titlebar
        rule = {
            class = "etl.exe",
        },
        properties = {
            titlebars_enabled = false,
            floating = true,
            fullscreen = true,
        },
        -- Lazarus and lazarus-apps: hint issue fixes
        rule = {
           type = "utility"
        },
        properties = {
            floating = true,
            focusable = false,
            ontop = true,
        },
    },
}

-- {{{ Signals
-- Signal function to execute when a new client appears.
client.connect_signal("manage", function(c)

    -- Avoids centering tooltips/hints on the screen
    local excluded_types = {
        utility = true,
        tooltip = true,
        popup_menu = true,
        dropdown_menu = true,
        combo = true,
    }

    if excluded_types[c.type] then
        c.skip_taskbar = true
        c.skip_pager = true
        c.focusable = false
        c.above = true
        return
    end

    -- Avoids windows out of the screen
    if awesome.startup
        and not c.size_hints.user_position
        and not c.size_hints.program_position then
        awful.placement.no_offscreen(c)
    end

    -- Child windows: centered relative to the parent window
    if c.transient_for and c.transient_for.valid then
        awful.placement.centered(c, {
            parent = c.transient_for
        })
    else
        -- Independent windows: centered on the screen
        awful.placement.centered(c, {
            honor_workarea = true
        })
    end

end)

-- Add a titlebar if titlebars_enabled is set to true in the rules.
client.connect_signal("request::titlebars", function(c)
    -- buttons for the titlebar
    local buttons = gears.table.join(
        awful.button({ }, 1, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.move(c)
        end),
        awful.button({ }, 3, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.resize(c)
        end)
    )

    awful.titlebar(c, { size = beautiful.titlebar_size }) : setup {
        { -- Left
            awful.titlebar.widget.iconwidget(c),
            buttons = buttons,
            layout  = wibox.layout.fixed.horizontal,
            forced_width = beautiful.titlebar_icon_width,
            forced_height = beautiful.titlebar_icon_height
        },
        { -- Middle
            { -- Title
                align  = beautiful.titlebar_text_align,
                font = beautiful.titlebar_text_font,
                widget = awful.titlebar.widget.titlewidget(c)
            },
            buttons = buttons,
            layout  = wibox.layout.flex.horizontal
        },
        { -- Right
 --           awful.titlebar.widget.floatingbutton (c),
            awful.titlebar.widget.maximizedbutton(c),
            awful.titlebar.widget.stickybutton   (c),
            awful.titlebar.widget.ontopbutton    (c),
            awful.titlebar.widget.closebutton    (c),
            layout = wibox.layout.fixed.horizontal()
        },
        layout = wibox.layout.align.horizontal
    }
end)

awesome.connect_signal("exit", function(restarting)
    cleanup_volume()
end)

-- Enable sloppy focus, so that focus follows mouse.
--client.connect_signal("mouse::enter", function(c)
--    c:emit_signal("request::activate", "mouse_enter", {raise = false})
--end)

client.connect_signal("mouse::enter", function(c)
    if c.type ~= "normal" then
        return
    end

    c:emit_signal("request::activate", "mouse_enter", {raise = false})
end)

client.connect_signal("focus", function(c) c.border_color = beautiful.border_focus end)
client.connect_signal("unfocus", function(c) c.border_color = beautiful.border_normal end)
-- }}}
