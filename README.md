# awesome-freebsd-theme
FreeBSD theme for awesome window manager

<img width="2560" height="1440" alt="image" src="https://github.com/user-attachments/assets/9b4f7c01-5538-468c-a738-90f937734021" />

## Installation

```
# cp -rf theme/freebsd /usr/local/share/awesome/themes/
# cp -rf config/awesome ~/.config/
```
## Theme notes
The theme includes FreeBSD wallpapers and icons. They can be changed from **~/.config/awesome/rc.lua** configuration file.

## Config notes
Configuration directory includes some basic widgets like battery.lua, brightness.lua, cpu.lua, launcher.lua, ram.lua and vol.lua. Additional, a custom.lua file is used to define keyboard shortcuts. Take a look into **~/.config/awesome/keys/custom.lua**

### battery widget (~/config/widgets/battery.lua)
Retrieve information from kernel state (via sysctl) and update **BATTERY** statistics every 30 seconds. A notification is displayed whenever the battery level is less than 18%.

### brightness widget (~/config/widgets/brightness.lua)
Change the screen brigthness using the xrandr tool. A notification is displayed whenever the brightness changes.

### cpu widget (~/config/widgets/cpu.lua)
Retrieve information from the kernel (via sysctl) and update **CPU** statistics every 3 seconds.

### launcher widget (~/config/widgets/launcher.lua)
Used to configure launcher apps and icons.

### ram widget (~/config/widgets/ram.lua)
Retrieve information from kernel state (via sysctl) and update **RAM** statistics every 5 seconds.

### vol widget (~/config/widgets/vol.lua)
Change the volume level using the pactl tool. A single click toggles mute/unmute, while a double click opens a PulseAudio mixer (e.g. pavucontrol-qt). A notification is displayed whenever the volume changes.

### rc.lua configuration file (~/config/rc.lua)
rc.lua configuration file is based on default config file. It needs some packages for work without issues: noto-sans, pavucontrol-qt, picom, qterminal, setxkbmap and xrandr. Change it following your own needs.

## Credits
The FreeBSD logo is trademarked: https://freebsdfoundation.org/legal/trademark-usage-terms-and-conditions/

The AwesomeWM logo is trademarked: https://awesomewm.org/

The wallpapers were created by Steven Anderson <stevenix@protonmail.com>: https://abnml.com
