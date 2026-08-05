#!/usr/bin/env bash
set -euo pipefail

fiji_die() {
  printf 'fiji: %s\n' "$*" >&2
  exit 1
}

fiji_require_command() {
  command -v "$1" >/dev/null 2>&1 || fiji_die "required command not found: $1"
}

fiji_write_managed_ignore_block() {
  local file=$1
  shift
  local temporary in_block line parent

  parent=${file%/*}
  mkdir -p "$parent"
  temporary="$file.fiji.$$"
  in_block=0
  : > "$temporary"

  if [ -f "$file" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      if [ "$line" = "# BEGIN FIJI MANAGED" ]; then
        in_block=1
      elif [ "$line" = "# END FIJI MANAGED" ]; then
        in_block=0
      elif [ "$in_block" -eq 0 ]; then
        printf '%s\n' "$line" >> "$temporary"
      fi
    done < "$file"
  fi

  if [ -s "$temporary" ]; then
    printf '\n' >> "$temporary"
  fi
  printf '%s\n' '# BEGIN FIJI MANAGED' >> "$temporary"
  for line in "$@"; do
    printf '%s\n' "$line" >> "$temporary"
  done
  printf '%s\n' '# END FIJI MANAGED' >> "$temporary"
  mv "$temporary" "$file"
}

fiji_remove_managed_ignore_block() {
  local file=$1
  local temporary in_block line

  [ -f "$file" ] || return 0
  temporary="$file.fiji.$$"
  in_block=0
  : > "$temporary"

  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$line" = "# BEGIN FIJI MANAGED" ]; then
      in_block=1
    elif [ "$line" = "# END FIJI MANAGED" ]; then
      in_block=0
    elif [ "$in_block" -eq 0 ]; then
      printf '%s\n' "$line" >> "$temporary"
    fi
  done < "$file"

  while [ -s "$temporary" ] && [ "$(tail -n 1 "$temporary")" = "" ]; do
    line_count=$(wc -l < "$temporary" | tr -d ' ')
    if [ "$line_count" -le 1 ]; then
      : > "$temporary"
      break
    fi
    head -n $((line_count - 1)) "$temporary" > "$temporary.trim"
    mv "$temporary.trim" "$temporary"
  done

  if [ -s "$temporary" ]; then
    mv "$temporary" "$file"
  else
    rm -f "$temporary" "$file"
  fi
}
