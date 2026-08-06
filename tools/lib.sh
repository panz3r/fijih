#!/usr/bin/env bash
set -euo pipefail

fiji_die() {
  printf 'fijih: %s\n' "$*" >&2
  exit 1
}

fiji_require_command() {
  command -v "$1" >/dev/null 2>&1 || fiji_die "required command not found: $1"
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
      ' '*|$'\t'*) continue ;;
      *:*) key=${line%%:*} ;;
      *) fiji_die "unsupported multiline frontmatter in $file: $line" ;;
    esac
    case "$key" in
      name|description|tools|user-invocable|disable-model-invocation|agents|model|argument-hint|agent|input) ;;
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
    prompt)
      fiji_frontmatter_value "$file" agent >/dev/null || fiji_die "prompt frontmatter lacks agent: $file"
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
