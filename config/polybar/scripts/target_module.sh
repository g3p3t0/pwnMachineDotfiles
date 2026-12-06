#!/bin/sh
TARGET_FILE="$HOME/.config/bin/target"
[ ! -f "$TARGET_FILE" ] && mkdir -p "$HOME/.config/bin" && touch "$TARGET_FILE"

ip_address=$(awk '{print $1}' "$TARGET_FILE")
machine_name=$(awk '{print $2}' "$TARGET_FILE")

if [ -n "$ip_address" ] && [ -n "$machine_name" ]; then
    echo "%{F#e51d0b}󰓾 %{F#ffffff}$ip_address - $machine_name"
elif [ -n "$ip_address" ]; then
    echo "%{F#e51d0b}󰓾 %{F#ffffff}$ip_address"
else
    echo "%{F#e51d0b}󰓾 %{F#ffffff}No target"
fi
