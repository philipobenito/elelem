#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# install.sh guards its interactive body, so sourcing it only defines the
# shared helpers (say_*, multiselect) without running the install.
# shellcheck source=install.sh
source "$SCRIPT_DIR/install.sh"

# ---------------------------------------------------------------------------
# Pure helper functions (no TTY required; exercisable from tests by sourcing)
# ---------------------------------------------------------------------------

# Validates a manifest base line. Returns 0 if valid, 1 otherwise.
# Usage: validate_manifest_base base manifest_name
validate_manifest_base() {
  local base="$1"
  local manifest_name="$2"

  if [[ -z "$base" ]]; then
    say_err "$manifest_name: base path is empty; skipping."
    return 1
  fi
  if [[ "$base" != /* ]]; then
    say_err "$manifest_name: base path '$base' is not absolute; skipping."
    return 1
  fi
  if [[ "$base" == *..* ]]; then
    say_err "$manifest_name: base path '$base' contains traversal segment; skipping."
    return 1
  fi
  return 0
}

# Validates a single manifest entry. Returns 0 if valid, 1 otherwise.
# Usage: validate_manifest_entry entry manifest_name
validate_manifest_entry() {
  local entry="$1"
  local manifest_name="$2"

  if [[ -z "$entry" ]]; then
    say_err "$manifest_name: empty entry; skipping manifest."
    return 1
  fi
  if [[ "$entry" == /* ]]; then
    say_err "$manifest_name: entry '$entry' is absolute; skipping manifest."
    return 1
  fi
  if [[ "$entry" == *..* ]]; then
    say_err "$manifest_name: entry '$entry' contains traversal segment; skipping manifest."
    return 1
  fi
  return 0
}

# Parses a manifest file and populates output arrays.
# On any validation failure, prints an error and returns 1.
# Usage: parse_manifest manifest_file out_base out_files out_gone
#   out_base  - name of a variable to set to the base path
#   out_files - name of an array variable to populate with existing files (absolute)
#   out_gone  - name of an array variable to populate with already-gone relative entries
parse_manifest() {
  local manifest_file="$1"
  local out_base="$2"
  local out_files="$3"
  local out_gone="$4"

  local manifest_name
  manifest_name="$(basename "$manifest_file")"

  local base=""
  local first_line=1
  local entries=()
  local invalid=0

  while IFS= read -r line; do
    if (( first_line )); then
      base="$line"
      first_line=0
      continue
    fi
    [[ -z "$line" ]] && continue
    entries+=("$line")
  done < "$manifest_file"

  validate_manifest_base "$base" "$manifest_name" || return 1

  local entry
  for entry in "${entries[@]+"${entries[@]}"}"; do
    validate_manifest_entry "$entry" "$manifest_name" || { invalid=1; break; }
  done
  (( invalid == 0 )) || return 1

  eval "${out_base}=\"\$base\""

  local _pf_files=()
  local _pf_gone=()
  for entry in "${entries[@]+"${entries[@]}"}"; do
    if [[ -f "$base/$entry" ]]; then
      _pf_files+=("$base/$entry")
    else
      _pf_gone+=("$entry")
    fi
  done

  eval "${out_files}=(\"\${_pf_files[@]+\${_pf_files[@]}}\")"
  eval "${out_gone}=(\"\${_pf_gone[@]+\${_pf_gone[@]}}\")"
  return 0
}

# Collects directory paths from the dirname of each entry, walking up to
# (but not including) base. Appends unique paths to the named array.
# Usage: collect_dirs_to_prune base entries_ref out_dirs_ref
collect_dirs_to_prune() {
  local base="$1"
  local entries_ref="$2"
  local out_dirs_ref="$3"

  local _cdp_entries=()
  eval "_cdp_entries=(\"\${${entries_ref}[@]+\${${entries_ref}[@]}}\")"

  local entry dir candidate
  local -a new_dirs=()

  for entry in "${_cdp_entries[@]+"${_cdp_entries[@]}"}"; do
    local stripped="${entry#"$base/"}"
    dir="$(dirname "$stripped")"
    while [[ -n "$dir" && "$dir" != "." && "$dir" != "/" ]]; do
      candidate="$base/$dir"
      [[ "$candidate" == "$base" ]] && break
      local already=0
      local existing_dir
      local _cdp_current=()
      eval "_cdp_current=(\"\${${out_dirs_ref}[@]+\${${out_dirs_ref}[@]}}\")"
      for existing_dir in "${_cdp_current[@]+"${_cdp_current[@]}"}"; do
        [[ "$existing_dir" == "$candidate" ]] && { already=1; break; }
      done
      for existing_dir in "${new_dirs[@]+"${new_dirs[@]}"}"; do
        [[ "$existing_dir" == "$candidate" ]] && { already=1; break; }
      done
      (( already )) || new_dirs+=("$candidate")
      dir="$(dirname "$dir")"
    done
  done

  for candidate in "${new_dirs[@]+"${new_dirs[@]}"}"; do
    eval "${out_dirs_ref}+=(\"\$candidate\")"
  done
}

prune_empty_dirs() {
  local dirs_ref="$1"
  local _ped_dirs=()
  eval "_ped_dirs=(\"\${${dirs_ref}[@]+\${${dirs_ref}[@]}}\")"

  local changed=1
  local dir
  while (( changed )); do
    changed=0
    for dir in "${_ped_dirs[@]+"${_ped_dirs[@]}"}"; do
      if [[ -d "$dir" ]] && rmdir "$dir" 2>/dev/null; then
        changed=1
      fi
    done
  done
}

# Plans, confirms and performs the removal for one manifest.
# Usage: uninstall_manifest manifest_file
uninstall_manifest() {
  local manifest_file="$1"

  local manifest_base=""
  local manifest_files=()
  local manifest_gone=()

  if ! parse_manifest "$manifest_file" manifest_base manifest_files manifest_gone; then
    say_err "could not parse $(basename "$manifest_file"); skipping."
    return 1
  fi

  say_step "Planned removal:"
  echo
  say_info "Manifest: $(basename "$manifest_file")"
  say_info "  Base: $manifest_base"

  if [[ ! -d "$manifest_base" ]]; then
    say_warn "  $manifest_base does not exist (already removed)."
  fi

  local _f _g _d
  for _f in "${manifest_files[@]+"${manifest_files[@]}"}"; do
    say_info "  delete: ${_f#"$manifest_base/"}"
  done

  for _g in "${manifest_gone[@]+"${manifest_gone[@]}"}"; do
    say_info "  (already gone): $_g"
  done

  if [[ "$(basename "$manifest_file")" == ".elelem-manifest-opencode" ]]; then
    say_warn "OpenCode settings will be left untouched. Check $manifest_base/opencode.json for unused rule globs after removal."
  fi

  local combined_entries=()
  for _f in "${manifest_files[@]+"${manifest_files[@]}"}"; do
    combined_entries+=("$_f")
  done
  for _g in "${manifest_gone[@]+"${manifest_gone[@]}"}"; do
    combined_entries+=("$manifest_base/$_g")
  done

  local all_dirs=()
  collect_dirs_to_prune "$manifest_base" combined_entries all_dirs

  if (( ${#all_dirs[@]} > 0 )); then
    echo
    say_info "Directories to prune (if empty after file removal):"
    for _d in "${all_dirs[@]}"; do
      say_info "  $_d"
    done
  fi

  echo

  local confirm_items=("Proceed with removal")
  local confirm_defaults=(0)
  local confirm_selected=()
  multiselect confirm_selected confirm_items confirm_defaults

  if (( ${#confirm_selected[@]} == 0 )); then
    say_info "Aborted. No changes made to $(basename "$manifest_file")."
    return 0
  fi

  for _f in "${manifest_files[@]+"${manifest_files[@]}"}"; do
    rm -f "$_f"
  done

  prune_empty_dirs all_dirs

  rm -f "$manifest_file"
  say_ok "removed $(basename "$manifest_file")"
}

uninstall_agents_guide() (
  local state="$1" kind="$2" root target temp entry last=1 other
  local confirm_items=("Proceed with removal") confirm_defaults=(0) confirm_selected=()
  root="$(head -n 1 "$state/files")" || exit 1
  target="$(head -n 1 "$state/$kind.guide")" || exit 1
  for other in "$state"/*.guide; do
    if [[ "$other" != "$state/$kind.guide" ]]; then last=0; fi
  done
  say_step "Planned removal for $kind"
  say_info "Remove the elelem section from $target"
  if (( last )); then
    say_info "Remove installed files from $root and prune empty directories"
    while read -r _ _ entry; do
      say_info "  $entry"
    done < <(tail -n +2 "$state/files")
  else
    say_info "Keep shared files in $root for the other guide."
  fi
  multiselect confirm_selected confirm_items confirm_defaults || exit 1
  (( ${#confirm_selected[@]} > 0 )) || exit 0
  temp="$(mktemp -d)" || exit 1
  trap "rm -rf $(printf '%q' "$temp")" EXIT
  check_agents_files "$root" "$state" || exit 1
  prepare_guide "$root" "$state" "$kind" "$temp" remove || exit 1
  local operation=detach
  if (( last )); then operation=remove; fi
  apply_agents_changes "$root" "$state" "$temp" "$operation" "$kind" || exit 1
)

uninstall_main() {
  local manifest_file record kind state found_any=0
  for record in "$SCRIPT_DIR"/.elelem-manifests/*/*.guide; do
    [[ -f "$record" ]] || continue
    state="${record%/*}"
    kind="$(basename "$record" .guide)"
    found_any=1
    uninstall_agents_guide "$state" "$kind" || return 1
  done
  for manifest_file in "$SCRIPT_DIR/.elelem-manifest-claude" "$SCRIPT_DIR/.elelem-manifest-opencode"; do
    [[ -f "$manifest_file" ]] || continue
    found_any=1
    uninstall_manifest "$manifest_file" || return 1
    echo
  done

  if (( found_any == 0 )); then
    say_info "Nothing to uninstall."
    return 0
  fi
  say_ok "Done."
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then

  if ! { : >/dev/tty; } 2>/dev/null; then
    say_err "this script requires an interactive terminal (/dev/tty is not accessible)."
    exit 1
  fi

  uninstall_main
fi
