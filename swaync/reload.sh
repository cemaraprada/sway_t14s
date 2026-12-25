#!/bin/bash
clear

swaync-client --reload-config
swaync-client --reload-css
swaymsg reload
