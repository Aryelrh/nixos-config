# Monitor commands

## Hyprland

```sh
# Enable external monitor
hyprctl keyword monitor "HDMI-A-1,1920x1080@100,1920x0,1"

# Disable external monitor
hyprctl keyword monitor "HDMI-A-1,disable"

# Disable laptop screen
hyprctl keyword monitor "eDP-1,disable"

# Enable laptop screen
hyprctl keyword monitor "eDP-1,1920x1080@60,0x0,1"
```

## Sway

```sh
swaymsg output HDMI-A-1 enable
swaymsg output HDMI-A-1 disable

swaymsg output eDP-1 enable
swaymsg output eDP-1 disable
```
