#!/usr/bin/env bash
# shellcheck source=../colors.sh
. "$HOME/.config/sketchybar/colors.sh"

if [ "$(aerospace list-monitors | wc -l | tr -d ' ')" -ge 2 ]; then
	sketchybar --set space.X drawing=on
else
	sketchybar --set space.X drawing=off
fi

FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"

if [ "$1" = "$FOCUSED" ]; then
	sketchybar --set "$NAME" icon.color="0xff${COL_GREEN}"
else
	sketchybar --set "$NAME" icon.color="0xff${COL_SNOW_WHITE}"
fi
