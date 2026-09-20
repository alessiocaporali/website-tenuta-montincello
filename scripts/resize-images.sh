#!/usr/bin/env bash
#
# Downscale raw camera photos into web-ready sources for src/assets/images.
#
# Astro's <Image> re-encodes to WebP at build time, so these outputs are the
# *sources* Astro works from, not what visitors download. 2000px on the long
# edge leaves headroom for a 2x retina hero (1600px CSS) without carrying
# 3-4MB originals in git.
#
# Usage:
#   scripts/resize-images.sh <src-dir> <out-dir> [max-dim] [quality]
#
# Re-runs skip files already present in <out-dir>, so an interrupted run just
# picks up where it stopped. Pass FORCE=1 to re-encode everything.

set -euo pipefail

SRC=${1:?usage: resize-images.sh <src-dir> <out-dir> [max-dim] [quality]}
OUT=${2:?usage: resize-images.sh <src-dir> <out-dir> [max-dim] [quality]}
MAX=${3:-2000}
QUALITY=${4:-82}
FORCE=${FORCE:-0}
JOBS=${JOBS:-$(nproc)}

# Source photos are tagged Display P3. Dropping that profile without a
# conversion makes browsers read the pixels as sRGB, which looks desaturated,
# so transform through lcms before stripping metadata.
SRGB_PROFILE=${SRGB_PROFILE:-/usr/share/color/icc/colord/sRGB.icc}

command -v convert >/dev/null || { echo "ImageMagick 'convert' not found" >&2; exit 1; }
[[ -d $SRC ]] || { echo "No such source directory: $SRC" >&2; exit 1; }

profile_args=()
if [[ -f $SRGB_PROFILE ]]; then
	profile_args=(-profile "$SRGB_PROFILE")
else
	echo "warning: $SRGB_PROFILE missing - colours may shift" >&2
fi

mkdir -p "$OUT"

# Exported so the xargs workers below can see them.
export OUT MAX QUALITY FORCE SRC
export PROFILE_ARGS="${profile_args[*]-}"

resize_one() {
	local src=$1
	local rel=${src#"$SRC"/}
	local dst="$OUT/${rel%.*}.jpg"

	if [[ $FORCE -ne 1 && -f $dst ]]; then
		echo "skip  $rel"
		return 0
	fi

	mkdir -p "$(dirname "$dst")"

	# -auto-orient must run before -strip, or rotation baked into EXIF is lost.
	# The '>' on -resize means shrink-only: smaller images pass through untouched.
	# shellcheck disable=SC2086
	if convert "$src" \
		-auto-orient \
		${PROFILE_ARGS} \
		-colorspace sRGB \
		-resize "${MAX}x${MAX}>" \
		-strip \
		-interlace Plane \
		-sampling-factor 4:2:0 \
		-quality "$QUALITY" \
		"$dst" 2>/dev/null
	then
		printf 'ok    %s  %s -> %s\n' "$rel" \
			"$(numfmt --to=iec "$(stat -c%s "$src")")" \
			"$(numfmt --to=iec "$(stat -c%s "$dst")")"
	else
		echo "FAIL  $rel" >&2
		rm -f "$dst"
		return 1
	fi
}
export -f resize_one

mapfile -d '' files < <(find "$SRC" -type f \
	\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.heic' \) -print0)

echo "Resizing ${#files[@]} images: max ${MAX}px, quality ${QUALITY}, ${JOBS} jobs"
echo

printf '%s\0' "${files[@]}" | xargs -0 -P "$JOBS" -I{} bash -c 'resize_one "$@"' _ {}

echo
echo "source: $(du -sh "$SRC" | cut -f1)   output: $(du -sh "$OUT" | cut -f1)"

# Anything that isn't an image gets left behind - say so rather than silently
# dropping it (e.g. floor-plan PDFs mixed in with the photos).
skipped=$(find "$SRC" -type f \
	! \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.heic' \) -printf '  %p\n')
if [[ -n $skipped ]]; then
	echo
	echo "Not images, left in place:"
	echo "$skipped"
fi
