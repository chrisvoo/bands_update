#!/bin/bash

convert_flac_to_mp3() {
    local folder="$1"

    # Check that a folder was specified
    if [[ -z "$folder" ]]; then
        echo "Error: No folder specified."
        return 1
    fi

    # Check that the folder exists
    if [[ ! -d "$folder" ]]; then
        echo "Error: Folder does not exist: $folder"
        return 1
    fi

    # Check that the folder is readable
    if [[ ! -r "$folder" ]]; then
        echo "Error: Folder is not readable: $folder"
        return 1
    fi

    # Convert FLAC files to MP3
    find "$folder" -type f -name "*.flac" -print0 |
    while IFS= read -r -d '' f; do
        local dir name

        dir=$(dirname "$f")
        name=$(basename "$f" .flac)

        if ffmpeg -nostdin -hide_banner -i "$f" \
            -f mp3 -codec:a libmp3lame -ac 2 -q:a 0 \
            -map_metadata 0 -id3v2_version 3 \
            "${dir}/${name}.mp3.temp"; then

            if mv "${dir}/${name}.mp3.temp" "${dir}/${name}.mp3"; then
                rm -- "$f"
                echo "Converted: $f"
            else
                echo "Error: Could not move converted file: $f"
                rm -f -- "${dir}/${name}.mp3.temp"
            fi
        else
            echo "Error: Conversion failed: $f"
            rm -f -- "${dir}/${name}.mp3.temp"
        fi
    done
}

convert_flac_to_mp3 "$1"