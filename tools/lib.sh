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

fiji_frontmatter_value() {
  local file=$1
  local requested=$2
  local line key value opened closed
  opened=0
  closed=0

  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$opened" -eq 0 ]; then
      [ "$line" = "---" ] || return 1
      opened=1
      continue
    fi
    if [ "$line" = "---" ]; then
      closed=1
      break
    fi
    case "$line" in
      ''|'#'*) continue ;;
    esac
    key=${line%%:*}
    if [ "$key" = "$requested" ]; then
      value=${line#*:}
      while [ "${value# }" != "$value" ]; do value=${value# }; done
      case "$value" in
        \"*\") value=${value#\"}; value=${value%\"} ;;
        \'*\') value=${value#\'}; value=${value%\'} ;;
      esac
      printf '%s\n' "$value"
      return 0
    fi
  done < "$file"

  [ "$closed" -eq 1 ] || return 1
  return 1
}

fiji_validate_frontmatter() {
  local file=$1
  local kind=$2
  local line key opened closed seen
  opened=0
  closed=0
  seen=' '

  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$opened" -eq 0 ]; then
      [ "$line" = "---" ] || fiji_die "frontmatter must start on line one: $file"
      opened=1
      continue
    fi
    if [ "$line" = "---" ]; then
      closed=1
      break
    fi
    case "$line" in
      ''|'#'*) continue ;;
      *:*) key=${line%%:*} ;;
      *) fiji_die "unsupported multiline frontmatter in $file: $line" ;;
    esac
    case "$key" in
      name|description|tools|user-invocable|disable-model-invocation|agents|model|argument-hint|agent) ;;
      *) fiji_die "unsupported $kind frontmatter key in $file: $key" ;;
    esac
    case "$seen" in
      *" $key "*) fiji_die "duplicate frontmatter key in $file: $key" ;;
    esac
    seen="$seen$key "
  done < "$file"

  [ "$closed" -eq 1 ] || fiji_die "frontmatter is not closed: $file"
  for key in name description; do
    fiji_frontmatter_value "$file" "$key" >/dev/null || fiji_die "$kind frontmatter lacks $key: $file"
  done
  case "$kind" in
    agent)
      fiji_frontmatter_value "$file" tools >/dev/null || fiji_die "agent frontmatter lacks tools: $file"
      fiji_frontmatter_value "$file" user-invocable >/dev/null || fiji_die "agent frontmatter lacks user-invocable: $file"
      ;;
    prompt)
      fiji_frontmatter_value "$file" agent >/dev/null || fiji_die "prompt frontmatter lacks agent: $file"
      fiji_frontmatter_value "$file" tools >/dev/null || fiji_die "prompt frontmatter lacks tools: $file"
      ;;
    skill) ;;
    *) fiji_die "unknown frontmatter kind: $kind" ;;
  esac
}

fiji_validate_phase_result_fixture() {
  local file=$1
  local line rest key seen
  seen=' '
  [ -s "$file" ] || fiji_die "phase-result fixture is missing or empty: $file"

  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      '  "'*)
        rest=${line#  \"}
        key=${rest%%\"*}
        case "$key" in
          schema|phase|outcome|transition|summary|artifacts|validations|risks|evidence|next_recommended_phase) ;;
          *) fiji_die "unknown top-level phase-result key in $file: $key" ;;
        esac
        case "$seen" in
          *" $key "*) fiji_die "duplicate top-level phase-result key in $file: $key" ;;
        esac
        seen="$seen$key "
        ;;
    esac
  done < "$file"

  for key in schema phase outcome transition summary artifacts validations risks evidence next_recommended_phase; do
    case "$seen" in
      *" $key "*) ;;
      *) fiji_die "phase-result fixture lacks top-level key in $file: $key" ;;
    esac
  done
  grep -F '"schema": "fiji/phase-result/v1"' "$file" >/dev/null || \
    fiji_die "phase-result fixture has the wrong schema: $file"
}
