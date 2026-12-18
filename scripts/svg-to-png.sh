#!/bin/sh
set -eu

usage() {
	printf 'Usage: %s INPUT.svg [OUTPUT.png]\n' "$0" >&2
	exit 2
}

[ "$#" -ge 1 ] && [ "$#" -le 2 ] || usage

input=$1
[ -f "$input" ] || {
	printf 'Input file not found: %s\n' "$input" >&2
	exit 1
}

if [ "$#" -eq 2 ]; then
	output=$2
else
	case "$input" in
		*/*)
			input_dir=${input%/*}
			[ -n "$input_dir" ] || input_dir=/
			;;
		*)
			input_dir=.
			;;
	esac
	input_name=${input##*/}
	output="$input_dir/${input_name%.*}.png"
fi

if command -v magick >/dev/null 2>&1; then
	magick "$input" "$output"
elif command -v rsvg-convert >/dev/null 2>&1; then
	rsvg-convert -f png "$input" -o "$output"
elif command -v sips >/dev/null 2>&1; then
	sips -s format png "$input" --out "$output"
else
	printf 'No supported SVG converter found (install ImageMagick or librsvg).\n' >&2
	exit 1
fi

printf 'Created %s\n' "$output"
