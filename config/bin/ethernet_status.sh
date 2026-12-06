#!/bin/sh
IP=$(ip -4 addr show | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | grep -v '^127\.' | grep -v '^10\.10\.' | head -n 1)
echo "%{F#2495e7}󰈀 %{F#ffffff}${IP:-Disconnected}"
