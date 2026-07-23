#!/usr/bin/env bash
set -euo pipefail

fiji_die() {
  printf 'fijih: %s\n' "$*" >&2
  exit 1
}

fiji_require_command() {
  command -v "$1" >/dev/null 2>&1 || fiji_die "required command not found: $1"
}

fiji_assert_safe_relative_path() {
  local path=$1
  [ -n "$path" ] || fiji_die "path must not be empty"
  case "$path" in
    /*) fiji_die "absolute path is not allowed: $path" ;;
  esac
  case "/$path/" in
    */../*) fiji_die "parent traversal is not allowed: $path" ;;
  esac
}

fiji_projection_destination_is_allowed() {
  case "$1" in
    .github/agents/fiji-*.agent.md) return 0 ;;
    .github/prompts/fiji-*.prompt.md) return 0 ;;
    .agents/skills/fiji-*/SKILL.md) return 0 ;;
    *) return 1 ;;
  esac
}

fiji_render_projection() {
  local source=$1
  local source_relative=$2
  local version=$3
  local output=$4
  local checksum_line checksum checksum_tail bytes line line_number

  checksum_line=$(cksum "$source")
  checksum=${checksum_line%% *}
  checksum_tail=${checksum_line#* }
  bytes=${checksum_tail%% *}
  line_number=0

  : > "$output"
  while IFS= read -r line || [ -n "$line" ]; do
    line_number=$((line_number + 1))
    if [ "$line_number" -eq 1 ]; then
      [ "$line" = "---" ] || fiji_die "projected Markdown must start with YAML frontmatter: $source_relative"
      printf '%s\n' "$line" >> "$output"
      printf '# FIJI-GENERATED source=%s version=%s cksum=%s:%s\n' \
        "$source_relative" "$version" "$checksum" "$bytes" >> "$output"
    else
      printf '%s\n' "$line" >> "$output"
    fi
  done < "$source"

  [ "$line_number" -gt 1 ] || fiji_die "projected source is empty or incomplete: $source_relative"
}

fiji_write_managed_ignore_block() {
  local file=$1
  shift
  local temporary in_block line

  mkdir -p "${file%/*}"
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

fiji_read_version() {
  local root=$1
  [ -s "$root/VERSION" ] || fiji_die "VERSION is missing or empty under $root"
  IFS= read -r FIJI_VERSION < "$root/VERSION"
  [ -n "$FIJI_VERSION" ] || fiji_die "VERSION must not be empty"
}
