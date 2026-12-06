#!/bin/sh
IFACE=$(ip a | grep tun0 | awk '{print $2}' | tr -d ':')

if [ "$IFACE" = "tun0" ]; then
    echo "%{F#1bbf3e}󰆧 %{F#ffffff}$(ip -4 addr show tun0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}')"
else
    echo "%{F#1bbf3e}󰆧 %{F#ffffff}Disconnected"
fi
