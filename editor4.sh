#!/bin/sh
printf '\033c\033]0;%s\a' Kasaneditor (4.7)
base_path="$(dirname "$(realpath "$0")")"
"$base_path/editor4.x86_64" "$@"
