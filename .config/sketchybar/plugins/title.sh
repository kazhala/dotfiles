#!/usr/bin/env bash

if [ "$SENDER" = "front_app_switched" ]; then
	sketchybar --set "$NAME" label="$INFO"
elif [ -z "$(aerospace list-windows --workspace focused)" ]; then
	sketchybar --set "$NAME" label=""
else
	APP=$(aerospace list-windows --workspace focused --format '%{app-name}' | head -1)
	sketchybar --set "$NAME" label="$APP"
fi
