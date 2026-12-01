#!/usr/bin/env bash

get_current_resolution()
{
	hyprctl monitors all | awk '{ print $1 }' | grep '[0-9].*x[0-9].*' | sed 's/@.*//' | awk 'NR == 1'
}

currentres=$(get_current_resolution)

if [ "$currentres" == "1920x1080" ]; then
	echo "lowres"

	hyprctl eval 'hl.monitor({ output = "eDP-1", mode = "1280x720" })'
else
	echo "highres"

	hyprctl reload
fi
