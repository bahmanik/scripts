#!/bin/bash

# Usage: ./makepdf.sh /path/to/parent_dir

parent="$1"

# Validate input
if [[ -z "$parent" ]]; then
    echo "Error: no directory provided."
    exit 1
fi

if [[ ! -d "$parent" ]]; then
    echo "Error: '$parent' is not a directory."
    exit 1
fi

for dir in "$parent"/*; do
    [[ -d "$dir" ]] || continue

    echo "Checking: $dir"

    # Find supported images and sort numerically
    mapfile -t images < <(find "$dir" -maxdepth 1 -iregex '.*\.\(jpg\|jpeg\|png\|bmp\|webp\|tiff\)' -printf "%f\n" | sort -V)

    if [[ ${#images[@]} -eq 0 ]]; then
        echo "  No images found. Skipping."
        continue
    fi

    # Create temp list with full paths
    fullpaths=()
    for img in "${images[@]}"; do
        p="$dir/$img"
        if [[ ! -r "$p" ]]; then
            echo "  Warning: cannot read '$p', skipping."
            continue
        fi
        fullpaths+=("$p")
    done

    if [[ ${#fullpaths[@]} -eq 0 ]]; then
        echo "  No readable images. Skipping."
        continue
    fi

    output="$dir.pdf"

    echo "  Converting to: $output"

    # Run convert safely and capture errors
    if convert "${fullpaths[@]}" "$output" 2> "$dir/error.log"; then
        echo "  Success."
    else
        echo "  Failed. See error.log in: $dir"
        # If convert fails, remove incomplete output
        [[ -f "$output" ]] && rm "$output"
        continue
    fi
done
