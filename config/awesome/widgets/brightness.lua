local awful = require("awful")

local brightness = {}

brightness.output = video_output

brightness.current = 1.0
brightness.step = 0.05
brightness.min = 0.10
brightness.max = 1.0

function brightness.set(value)
    value = math.max(brightness.min, math.min(brightness.max, value))
    brightness.current = value

    send_notification(
        "Brightness has changed",
        string.format("%.0f", (brightness.current * 100)) .. "%",
        1
    )

    awful.spawn.with_shell(string.format(
        "xrandr --output %s --brightness %.2f",
        brightness.output,
        value
    ))
end

function brightness.up()
    brightness.set(brightness.current + brightness.step)
end

function brightness.down()
    brightness.set(brightness.current - brightness.step)
end

function brightness.reset()
    brightness.set(1.0)
end

return brightness

