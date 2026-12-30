#!/usr/bin/env bash

set -o noclobber -o noglob -o nounset -o pipefail
IFS=$'\n'

# If `use_preview_script` is set to `true`, this script's stdout is shown in
# the preview pane. ANSI color codes are supported. STDIN is disabled.

# Meanings of exit codes:
# code | meaning    | action of ranger
# -----+------------+-------------------------------------------
# 0    | success    | Display stdout as preview
# 1    | no preview | Display no preview at all
# 2    | plain text | Display the plain content of the file
# 3    | fix width  | Don't reload when width changes
# 4    | fix height | Don't reload when height changes
# 5    | fix both   | Don't ever reload
# 6    | image      | Display the image `$IMAGE_CACHE_PATH` points to as an image preview
# 7    | image      | Display the file directly as an image

# Script arguments
FILE_PATH="${1}"         # Full path of the highlighted file
PV_WIDTH="${2}"          # Width of the preview pane (number of fitting characters)
# shellcheck disable=SC2034 # PV_HEIGHT is provided for convenience
PV_HEIGHT="${3}"         # Height of the preview pane (number of fitting characters)
IMAGE_CACHE_PATH="${4}"  # Full path that should be used to cache image preview
PV_IMAGE_ENABLED="${5}"  # 'True' if image previews are enabled, 'False' otherwise.

FILE_EXTENSION="${FILE_PATH##*.}"
FILE_EXTENSION_LOWER="$(printf "%s" "${FILE_EXTENSION}" | tr '[:upper:]' '[:lower:]')"

# Settings
HIGHLIGHT_SIZE_MAX=262143  # 256KiB
HIGHLIGHT_TABWIDTH=${HIGHLIGHT_TABWIDTH:-8}
HIGHLIGHT_STYLE=${HIGHLIGHT_STYLE:-pablo}
HIGHLIGHT_OPTIONS="--replace-tabs=${HIGHLIGHT_TABWIDTH} --style=${HIGHLIGHT_STYLE} ${HIGHLIGHT_OPTIONS:-}"
PYGMENTIZE_STYLE=${PYGMENTIZE_STYLE:-autumn}

# ---------------------------------------------------------------------------
# Image rendering. ranger's w3m preview is inert inside tmux: w3mimgdisplay
# draws straight into the terminal via X, so under a multiplexer nothing
# shows. There we render the image as ANSI art with chafa instead, because
# chafa output is plain text and survives muxing (same as every text preview).
# Outside tmux we hand the file / cache back to ranger (exit 6/7) and let w3m
# draw it. Both are real X11 graphics in bare alacritty.
# ---------------------------------------------------------------------------
in_tmux() {
    [ -n "${TMUX:-}" ]
}

emit_cached_image() {
    # Renders the thumbnail already written to ${IMAGE_CACHE_PATH}.
    if in_tmux; then
        chafa --size "${PV_WIDTH}x${PV_HEIGHT}" -- "${IMAGE_CACHE_PATH}" && exit 5
        exit 1
    fi
    exit 6
}

handle_extension() {
    case "${FILE_EXTENSION_LOWER}" in
        # Archive
        a|ace|alz|arc|arj|bz|bz2|cab|cpio|deb|gz|jar|lha|lz|lzh|lzma|lzo|\
        rpm|rz|t7z|tar|tbz|tbz2|tgz|tlz|txz|tZ|tzo|war|xpi|xz|Z|zip)
            atool --list -- "${FILE_PATH}" && exit 5
            bsdtar --list --file "${FILE_PATH}" && exit 5
            ;;
        rar)
            # Avoid password prompt by providing empty password
            unrar lt -p- -- "${FILE_PATH}" && exit 5
            bsdtar --list --file "${FILE_PATH}" && exit 5
            ;;
        7z)
            # Avoid password prompt by providing empty password
            7z l -p -- "${FILE_PATH}" && exit 5
            ;;

        # PDF — text conversion (the image thumbnail lives in handle_image)
        pdf)
            pdftotext -l 10 -nopgbrk -q -- "${FILE_PATH}" - | \
              fmt -w "${PV_WIDTH}" && exit 5
            mutool draw -F txt -i -- "${FILE_PATH}" 1-10 | \
              fmt -w "${PV_WIDTH}" && exit 5
            exiftool "${FILE_PATH}" && exit 5
            ;;

        # BitTorrent (transmission-show is an optional dep)
        torrent)
            transmission-show -- "${FILE_PATH}" && exit 5
            ;;

        # OpenDocument
        odt|ods|odp|sxw)
            odt2txt "${FILE_PATH}" && exit 5
            pandoc -s -t markdown -- "${FILE_PATH}" && exit 5
            ;;

        # XLSX (xlsx2csv is an optional dep)
        xlsx)
            xlsx2csv -- "${FILE_PATH}" && exit 5
            ;;

        # HTML
        htm|html|xhtml)
            w3m -dump "${FILE_PATH}" && exit 5
            lynx -dump -- "${FILE_PATH}" && exit 5
            elinks -dump "${FILE_PATH}" && exit 5
            pandoc -s -t markdown -- "${FILE_PATH}" && exit 5
            ;;

        # JSON
        json)
            jq --color-output . "${FILE_PATH}" && exit 5
            python -m json.tool -- "${FILE_PATH}" && exit 5
            ;;

        # Direct Stream Digital/Transfer (DSDIFF) and wavpack aren't detected
        # by file(1).
        dff|dsf|wv|wvc)
            mediainfo "${FILE_PATH}" && exit 5
            exiftool "${FILE_PATH}" && exit 5
            ;; # Continue with next handler on failure
    esac
}

handle_image() {
    # Size of a rendered thumbnail. Programs that keep the aspect ratio from a
    # single dimension use the width.
    local DEFAULT_SIZE="1920x1080"

    local mimetype="${1}"
    case "${mimetype}" in
        # SVG
        image/svg+xml|image/svg)
            convert -- "${FILE_PATH}" "${IMAGE_CACHE_PATH}" && emit_cached_image
            ;;

        # DjVu
        image/vnd.djvu)
            ddjvu -format=tiff -quality=90 -page=1 -size="${DEFAULT_SIZE}" \
                  - "${IMAGE_CACHE_PATH}" < "${FILE_PATH}" \
                  && emit_cached_image
            ;;

        # Image
        image/*)
            local orientation
            orientation="$( identify -format '%[EXIF:Orientation]\n' -- "${FILE_PATH}" )"
            # If orientation data is present and the image actually needs
            # rotating ("1" means no rotation)...
            if [[ -n "$orientation" && "$orientation" != 1 ]]; then
                # ...auto-rotate into the cache.
                convert -- "${FILE_PATH}" -auto-orient "${IMAGE_CACHE_PATH}" \
                    && emit_cached_image
            fi
            # In tmux, show the image as ANSI art; otherwise let w3m draw it.
            if in_tmux; then
                chafa --size "${PV_WIDTH}x${PV_HEIGHT}" -- "${FILE_PATH}" && exit 5
            fi
            exit 7;;

        # Video — thumbnail the first frame
        video/*)
            ffmpegthumbnailer -i "${FILE_PATH}" -o "${IMAGE_CACHE_PATH}" -s 0 \
                && emit_cached_image
            ;;

        # PDF — rasterize the first page
        application/pdf)
            pdftoppm -f 1 -l 1 \
                     -scale-to-x "${DEFAULT_SIZE%x*}" \
                     -scale-to-y -1 \
                     -singlefile \
                     -jpeg -tiffcompression jpeg \
                     -- "${FILE_PATH}" "${IMAGE_CACHE_PATH%.*}" \
                && emit_cached_image
            ;;

        # ePub covers — self-written (no calibre / epub-thumbnailer here):
        # grab the cover image, else the first image, straight out of the zip.
        # MOBI/FB2 aren't zips, so they fall through to the text handlers.
        application/epub+zip|application/x-mobipocket-ebook|\
        application/x-fictionbook+xml)
            cover="$(unzip -Z1 -- "${FILE_PATH}" 2>/dev/null \
                | grep -iE '\.(jpe?g|png)$' \
                | grep -iE 'cover' | head -n1)"
            [ -z "$cover" ] && cover="$(unzip -Z1 -- "${FILE_PATH}" 2>/dev/null \
                | grep -iE '\.(jpe?g|png)$' | head -n1)"
            if [ -n "$cover" ]; then
                unzip -p -- "${FILE_PATH}" "$cover" 2>/dev/null \
                    | convert - -resize "${DEFAULT_SIZE%x*}x>" "${IMAGE_CACHE_PATH}" \
                    && emit_cached_image
            fi
            ;;

        # First image inside an archive (useful for comic collections).
        application/zip|application/x-cbz|application/x-cbr|application/x-rar|\
        application/x-7z-compressed|application/x-xz|application/x-bzip2|\
        application/x-gzip|application/gzip|application/x-tar)
            fn="$(bsdtar --list --file "${FILE_PATH}" 2>/dev/null \
                | grep -iE '\.(jpe?g|png|gif|bmp|webp)$' | head -n1)"
            if [ -n "$fn" ]; then
                bsdtar --extract --to-stdout --file "${FILE_PATH}" -- "$fn" 2>/dev/null \
                    | convert - -resize "${DEFAULT_SIZE%x*}x>" "${IMAGE_CACHE_PATH}" \
                    && emit_cached_image
            fi
            ;;

        # Font (fontimage is an optional dep)
        application/font*|application/*opentype)
            preview_png="/tmp/$(basename "${IMAGE_CACHE_PATH%.*}").png"
            if fontimage -o "${preview_png}" \
                         --pixelsize "120" \
                         --fontname \
                         --pixelsize "80" \
                         --text "  ABCDEFGHIJKLMNOPQRSTUVWXYZ  " \
                         --text "  abcdefghijklmnopqrstuvwxyz  " \
                         --text "  0123456789.:,;(*!?') ff fl fi ffi ffl  " \
                         --text "  The quick brown fox jumps over the lazy dog.  " \
                         "${FILE_PATH}";
            then
                convert -- "${preview_png}" "${IMAGE_CACHE_PATH}" \
                    && rm "${preview_png}" \
                    && emit_cached_image
                rm -f "${preview_png}"
            fi
            ;;
    esac
}

handle_mime() {
    local mimetype="${1}"
    case "${mimetype}" in
        # RTF and DOC
        text/rtf|*msword)
            # note: catdoc does not always work for .doc files
            catdoc -- "${FILE_PATH}" && exit 5
            ;;

        # DOCX, ePub, FB2 (using markdown)
        *wordprocessingml.document|*/epub+zip|*/x-fictionbook+xml)
            pandoc -s -t markdown -- "${FILE_PATH}" && exit 5
            ;;

        # XLS
        *ms-excel)
            xls2csv -- "${FILE_PATH}" && exit 5
            ;;

        # Text
        text/* | */xml)
            # Syntax highlight
            if [[ "$( stat --printf='%s' -- "${FILE_PATH}" )" -gt "${HIGHLIGHT_SIZE_MAX}" ]]; then
                exit 2
            fi
            if [[ "$( tput colors )" -ge 256 ]]; then
                local pygmentize_format='terminal256'
                local highlight_format='xterm256'
            else
                local pygmentize_format='terminal'
                local highlight_format='ansi'
            fi
            # bat first, highlight/pygmentize as fallback. --tabs 4: bat's
            # default (0) passes tabs through -> 8-wide in the terminal.
            env COLORTERM=8bit bat --color=always --style="plain" --tabs 4 \
                -- "${FILE_PATH}" && exit 5
            env HIGHLIGHT_OPTIONS="${HIGHLIGHT_OPTIONS}" highlight \
                --out-format="${highlight_format}" \
                --force -- "${FILE_PATH}" && exit 5
            pygmentize -f "${pygmentize_format}" -O "style=${PYGMENTIZE_STYLE}"\
                -- "${FILE_PATH}" && exit 5
            exit 2;;

        # DjVu
        image/vnd.djvu)
            djvutxt "${FILE_PATH}" | fmt -w "${PV_WIDTH}" && exit 5
            exiftool "${FILE_PATH}" && exit 5
            ;;

        # Image (metadata fallback; the image itself is handled in handle_image)
        image/*)
            exiftool "${FILE_PATH}" && exit 5
            ;;

        # Video and audio
        video/* | audio/*)
            mediainfo "${FILE_PATH}" && exit 5
            exiftool "${FILE_PATH}" && exit 5
            ;;
    esac
}

handle_fallback() {
    echo '----- File Type Classification -----' && file --dereference --brief -- "${FILE_PATH}" && exit 5
}


MIMETYPE="$( file --dereference --brief --mime-type -- "${FILE_PATH}" )"
if [[ "${PV_IMAGE_ENABLED}" == 'True' ]]; then
    handle_image "${MIMETYPE}"
fi
handle_extension
handle_mime "${MIMETYPE}"
handle_fallback

exit 1
