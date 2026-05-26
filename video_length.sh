#!/usr/bin/env bash

# Map: directory path -> total seconds of videos directly in that dir
declare -A folder_totals

# 1) First pass: compute per-directory totals (only files directly inside each dir)
while IFS= read -r -d '' dir; do
  total=$(find "$dir" -maxdepth 1 -iregex '.*\.\(mp4\|mkv\|mov\|avi\|webm\)' \
    -exec ffprobe -v error -show_entries format=duration \
    -of default=nw=1:nk=1 {} \; | awk '{sum+=$1} END {print sum}')

  # skip dirs with no videos directly inside
  [[ -z "$total" ]] && continue

  # round float seconds → integer
  total_int=$(printf "%.0f" "$total")

  folder_totals["$dir"]=$total_int

  # print per-directory (only own files)
  h=$(( total_int / 3600 ))
  m=$(( (total_int % 3600) / 60 ))
  s=$(( total_int % 60 ))

  printf "%-50s : %02d:%02d:%02d\n" "$dir" "$h" "$m" "$s"

done < <(find . -type d -print0)

echo
echo "──────────────────────────────────────────────────────"
echo "TOTALS FOR IMMEDIATE CHILD FOLDERS (RECURSIVE):"
echo "──────────────────────────────────────────────────────"

grand_total=0

# 2) For each immediate child of '.', sum all its subtree
for child in ./*/; do
  child="${child%/}"  # remove trailing slash like ./Dade Algorithm

  [[ -d "$child" ]] || continue

  child_total=0

  # sum totals of all dirs under this child (including itself)
  for dir in "${!folder_totals[@]}"; do
    if [[ "$dir" == "$child" || "$dir" == "$child"/* ]]; then
      child_total=$(( child_total + folder_totals["$dir"] ))
    fi
  done

  # if no videos in entire subtree, skip
  (( child_total == 0 )) && continue

  grand_total=$(( grand_total + child_total ))

  H=$(( child_total / 3600 ))
  M=$(( (child_total % 3600) / 60 ))
  S=$(( child_total % 60 ))

  printf "%-50s : %02d:%02d:%02d\n" "$child" "$H" "$M" "$S"
done

echo "──────────────────────────────────────────────────────"

# 3) Grand total of all immediate children
H=$(( grand_total / 3600 ))
M=$(( (grand_total % 3600) / 60 ))
S=$(( grand_total % 60 ))
printf "%-50s : %02d:%02d:%02d\n" "SUM OF ALL IMMEDIATE CHILDREN" "$H" "$M" "$S"
