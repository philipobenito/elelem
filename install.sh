#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULES_SOURCE="$SCRIPT_DIR/rules"
SKILLS_SOURCE="$SCRIPT_DIR/skills"

# ---------------------------------------------------------------------------
# Output helpers
# ---------------------------------------------------------------------------

# ANSI colour palette and tiny logging helpers.
#
# Colours are emitted only when stdout is a real terminal, NO_COLOR is unset
# (https://no-color.org), and TERM is not "dumb". When any of those checks fail,
# every colour variable expands to the empty string, so the helpers degrade to
# plain ASCII automatically — safe for `./install.sh > log.txt` and CI logs.
#
# The visual prefixes ("Error:", "Warning:") are kept literal so existing
# `grep -E '^(Error|Warning):'` scans of saved logs still work; the colour is
# only a visual layer on top.
if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]] && [[ "${TERM:-}" != "dumb" ]]; then
  ELELEM_C_RESET=$'\033[0m'
  ELELEM_C_BOLD=$'\033[1m'
  ELELEM_C_DIM=$'\033[2m'
  ELELEM_C_RED=$'\033[31m'
  ELELEM_C_GREEN=$'\033[32m'
  ELELEM_C_YELLOW=$'\033[33m'
  ELELEM_C_BLUE=$'\033[34m'
  ELELEM_C_CYAN=$'\033[36m'
else
  ELELEM_C_RESET=""
  ELELEM_C_BOLD=""
  ELELEM_C_DIM=""
  ELELEM_C_RED=""
  ELELEM_C_GREEN=""
  ELELEM_C_YELLOW=""
  ELELEM_C_BLUE=""
  ELELEM_C_CYAN=""
fi

# say_step "msg"   - bold blue ==> for major install phases
# say_info "msg"   - cyan bullet for neutral status
# say_ok   "msg"   - green for completion / success
# say_warn "msg"   - yellow "Warning:" to stderr
# say_err  "msg"   - red "Error:" to stderr
say_step() { printf '%s==>%s %s%s%s\n' "$ELELEM_C_BLUE"   "$ELELEM_C_RESET" "$ELELEM_C_BOLD" "$*" "$ELELEM_C_RESET"; }
say_info() { printf '%s -%s %s\n'      "$ELELEM_C_CYAN"   "$ELELEM_C_RESET" "$*"; }
say_ok()   { printf '%s  ok%s %s\n'    "$ELELEM_C_GREEN"  "$ELELEM_C_RESET" "$*"; }
say_warn() { printf '%sWarning:%s %s\n' "$ELELEM_C_YELLOW" "$ELELEM_C_RESET" "$*" >&2; }
say_err()  { printf '%sError:%s %s\n'   "$ELELEM_C_RED"    "$ELELEM_C_RESET" "$*" >&2; }

# ---------------------------------------------------------------------------
# Interactive selectors
# ---------------------------------------------------------------------------

# Interactive checkbox selector.
# Usage: multiselect RESULT_VAR items defaults
#   RESULT_VAR  - name of a global array variable to populate with selected items
#   items       - name of an array variable (in caller scope) with the item labels
#   defaults    - name of an array variable (in caller scope) where each element is
#                 1 (initially selected) or 0 (initially unselected)
#
# Does NOT use local -n; compatible with bash 3.2+.
# All tput calls are wrapped in || true so a dumb terminal does not abort the script.
multiselect() {
  local result_var="$1"
  local items_ref="$2"
  local defaults_ref="$3"

  [[ "$result_var"   =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "multiselect: invalid result variable name: $result_var"   >&2; return 1; }
  [[ "$items_ref"    =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "multiselect: invalid items variable name: $items_ref"    >&2; return 1; }
  [[ "$defaults_ref" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "multiselect: invalid defaults variable name: $defaults_ref" >&2; return 1; }

  local items_list defaults_list
  eval "items_list=(\"\${${items_ref}[@]+\${${items_ref}[@]}}\")"
  eval "defaults_list=(\"\${${defaults_ref}[@]+\${${defaults_ref}[@]}}\")"

  local count="${#items_list[@]}"
  local -a selected
  local i
  for (( i=0; i<count; i++ )); do
    selected[$i]="${defaults_list[$i]:-0}"
  done

  local cursor=0

  tput civis || true
  local _ms_old_exit _ms_old_int _ms_old_term
  _ms_old_exit="$(trap -p EXIT)"
  _ms_old_int="$(trap -p INT)"
  _ms_old_term="$(trap -p TERM)"
  # shellcheck disable=SC2064
  trap "tput cnorm || true; eval \"${_ms_old_exit:-trap - EXIT}\"; eval \"${_ms_old_int:-trap - INT}\"; eval \"${_ms_old_term:-trap - TERM}\"" EXIT INT TERM

  _multiselect_draw() {
    printf '%sSelect items (↑↓ to move, space to toggle, enter to confirm):%s\n' "$ELELEM_C_DIM" "$ELELEM_C_RESET"
    for (( i=0; i<count; i++ )); do
      local mark="[ ]"
      [[ "${selected[$i]}" == "1" ]] && mark="[x]"
      if (( i == cursor )); then
        echo "> $mark ${items_list[$i]}"
      else
        echo "  $mark ${items_list[$i]}"
      fi
    done
  }

  local lines=$(( count + 1 ))

  _multiselect_draw

  while true; do
    local key
    IFS= read -rsn1 key </dev/tty
    if [[ "$key" == $'\x1b' ]]; then
      local rest
      IFS= read -rsn2 rest </dev/tty || true
      key="${key}${rest}"
    fi

    case "$key" in
      $'\x1b[A')
        (( cursor > 0 )) && (( cursor-- )) || true
        ;;
      $'\x1b[B')
        (( cursor < count - 1 )) && (( cursor++ )) || true
        ;;
      ' ')
        if [[ "${selected[$cursor]}" == "1" ]]; then
          selected[$cursor]=0
        else
          selected[$cursor]=1
        fi
        ;;
      ''|$'\n'|$'\r')
        break
        ;;
    esac

    tput cuu "$lines" || true
    _multiselect_draw
  done

  tput cnorm || true
  eval "${_ms_old_exit:-trap - EXIT}"
  eval "${_ms_old_int:-trap - INT}"
  eval "${_ms_old_term:-trap - TERM}"

  local result_items=()
  for (( i=0; i<count; i++ )); do
    [[ "${selected[$i]}" == "1" ]] && result_items+=("${items_list[$i]}")
  done
  eval "${result_var}=(\"\${result_items[@]+\${result_items[@]}}\")"
  unset -f _multiselect_draw
}

# Interactive single-choice (radio) selector.
# Usage: singleselect RESULT_VAR items [default_index]
#   RESULT_VAR    - name of a global variable to populate with the chosen item label
#   items         - name of an array variable (in caller scope) with the item labels
#   default_index - (optional) initial cursor position; defaults to 0
#
# The cursor position IS the selection: arrows move, enter confirms. There is no
# toggle and no way to pick zero or more than one item, so callers do not need
# the count-checking dance that multiselect requires.
#
# Does NOT use local -n; compatible with bash 3.2+.
singleselect() {
  local result_var="$1"
  local items_ref="$2"
  local cursor="${3:-0}"

  [[ "$result_var" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "singleselect: invalid result variable name: $result_var" >&2; return 1; }
  [[ "$items_ref"  =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "singleselect: invalid items variable name: $items_ref"  >&2; return 1; }

  local items_list
  eval "items_list=(\"\${${items_ref}[@]+\${${items_ref}[@]}}\")"

  local count="${#items_list[@]}"
  if (( count == 0 )); then
    echo "singleselect: no items to choose from" >&2
    return 1
  fi
  if (( cursor < 0 || cursor >= count )); then
    cursor=0
  fi

  tput civis || true
  local _ss_old_exit _ss_old_int _ss_old_term
  _ss_old_exit="$(trap -p EXIT)"
  _ss_old_int="$(trap -p INT)"
  _ss_old_term="$(trap -p TERM)"
  # shellcheck disable=SC2064
  trap "tput cnorm || true; eval \"${_ss_old_exit:-trap - EXIT}\"; eval \"${_ss_old_int:-trap - INT}\"; eval \"${_ss_old_term:-trap - TERM}\"" EXIT INT TERM

  _singleselect_draw() {
    printf '%sUse ↑↓ to choose, enter to confirm:%s\n' "$ELELEM_C_DIM" "$ELELEM_C_RESET"
    local i
    for (( i=0; i<count; i++ )); do
      if (( i == cursor )); then
        echo "> (o) ${items_list[$i]}"
      else
        echo "  ( ) ${items_list[$i]}"
      fi
    done
  }

  local lines=$(( count + 1 ))

  _singleselect_draw

  while true; do
    local key
    IFS= read -rsn1 key </dev/tty
    if [[ "$key" == $'\x1b' ]]; then
      local rest
      IFS= read -rsn2 rest </dev/tty || true
      key="${key}${rest}"
    fi

    case "$key" in
      $'\x1b[A')
        (( cursor > 0 )) && (( cursor-- )) || true
        ;;
      $'\x1b[B')
        (( cursor < count - 1 )) && (( cursor++ )) || true
        ;;
      ''|$'\n'|$'\r')
        break
        ;;
    esac

    tput cuu "$lines" || true
    _singleselect_draw
  done

  tput cnorm || true
  eval "${_ss_old_exit:-trap - EXIT}"
  eval "${_ss_old_int:-trap - INT}"
  eval "${_ss_old_term:-trap - TERM}"

  eval "${result_var}=\"\${items_list[$cursor]}\""
  unset -f _singleselect_draw
}

# ---------------------------------------------------------------------------
# Install helpers
# ---------------------------------------------------------------------------

# Prompts the user to select an install scope and resolves the base install
# path: user scope (USER_BASE) or project scope (<project>/PROJECT_SUFFIX).
# Usage: resolve_install_base RESULT_VAR USER_BASE PROJECT_SUFFIX SCOPE_VAR
#   RESULT_VAR     - name of a global variable to populate with the resolved base path
#   USER_BASE      - absolute user-scope base, e.g. $HOME/.claude
#   PROJECT_SUFFIX - project-scope directory name, e.g. .claude
resolve_install_base() {
  local result_var="$1"
  local user_base="$2"
  local project_suffix="$3"
  local scope_var="$4"

  [[ "$result_var" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "resolve_install_base: invalid result variable name: $result_var" >&2; return 1; }
  [[ -n "$user_base" && -n "$project_suffix" ]] || { echo "resolve_install_base: user base and project suffix are required" >&2; return 1; }

  local scope_items scope_choice
  scope_items=("project  ->  <project>/$project_suffix/" "user  ->  $user_base/")
  echo "Install scope:"
  singleselect scope_choice scope_items 1

  local resolved_base=""
  case "$scope_choice" in
    project*)
      printf -v "$scope_var" project
      local project_path
      read -rp "Project path [$(pwd)]: " project_path
      project_path="${project_path:-$(pwd)}"
      if [[ ! -d "$project_path" ]]; then
        say_err "$project_path does not exist"
        return 1
      fi
      resolved_base="$(CDPATH= cd -P -- "$project_path" && pwd -P)/$project_suffix" || return 1
      ;;
    user*)
      printf -v "$scope_var" user
      resolved_base="$user_base"
      echo "Installing to $user_base/"
      ;;
    *)
      echo "Invalid choice." >&2
      return 1
      ;;
  esac

  eval "${result_var}=\"\$resolved_base\""
}

# Prunes stale entries from the manifest: files present in the old manifest but
# absent from the new install set are removed from disk.
# Usage: prune_stale_manifest_entries manifest_file base new_entries_ref
#   manifest_file   - path to the manifest file to read
#   base            - the current install base path
#   new_entries_ref - name of an array variable containing the newly installed relative paths
prune_stale_manifest_entries() {
  local manifest_file="$1"
  local base="$2"
  local new_entries_ref="$3"

  [[ -f "$manifest_file" ]] || return 0
  [[ "$new_entries_ref" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "prune_stale_manifest_entries: invalid new_entries variable name: $new_entries_ref" >&2; return 1; }

  local new_entries
  eval "new_entries=(\"\${${new_entries_ref}[@]+\${${new_entries_ref}[@]}}\")"

  local old_base=""
  local removed=0
  local first_line=1
  while IFS= read -r line; do
    if (( first_line )); then
      old_base="$line"
      first_line=0
      continue
    fi
    [[ -z "$line" ]] && continue
    if [[ "$old_base" != "$base" ]]; then
      continue
    fi
    local found=0
    local new_entry
    for new_entry in "${new_entries[@]+"${new_entries[@]}"}"; do
      if [[ "$new_entry" == "$line" ]]; then
        found=1
        break
      fi
    done
    if (( found == 0 )) && [[ -f "$base/$line" ]]; then
      rm "$base/$line"
      echo "  removed stale: $line"
      (( removed++ )) || true
    fi
  done < "$manifest_file"

  if (( removed > 0 )); then
    local rules_dir="$base/rules"
    local skills_dir="$base/skills"
    find "$rules_dir" "$skills_dir" -type d -empty -delete 2>/dev/null || true
  fi
}

# Writes a manifest file: first line is the base path, subsequent lines are the
# relative entries sorted alphabetically.
# Usage: write_manifest manifest_file base entries_ref
#   manifest_file - path to write
#   base          - install base path (first line of manifest)
#   entries_ref   - name of an array variable containing relative paths to record
write_manifest() {
  local manifest_file="$1"
  local base="$2"
  local entries_ref="$3"

  [[ "$entries_ref" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "write_manifest: invalid entries variable name: $entries_ref" >&2; return 1; }

  local entries
  eval "entries=(\"\${${entries_ref}[@]+\${${entries_ref}[@]}}\")"

  { echo "$base"; printf '%s\n' "${entries[@]+"${entries[@]}"}" | sort; } > "$manifest_file"
}

# Copies a list of source files into an output directory, preserving each
# file's path relative to the source directory, and appends a manifest entry
# for every installed file.
# Usage: install_files_from_dir source_dir output_dir manifest_prefix manifest_ref files_ref
#   source_dir      - absolute path to the source directory
#   output_dir      - absolute path to the destination directory
#   manifest_prefix - relative prefix prepended to each manifest entry (no trailing slash)
#   manifest_ref    - name of a caller array variable; new entries are appended
#   files_ref       - name of an array variable of source paths relative to source_dir
install_files_from_dir() {
  local source_dir="$1"
  local output_dir="$2"
  local manifest_prefix="$3"
  local manifest_ref="$4"
  local files_ref="$5"

  [[ "$manifest_ref" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "install_files_from_dir: invalid manifest_ref variable name: $manifest_ref" >&2; exit 1; }
  [[ "$files_ref"    =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { echo "install_files_from_dir: invalid files_ref variable name: $files_ref"       >&2; exit 1; }

  local _ifd_files
  eval "_ifd_files=(\"\${${files_ref}[@]+\${${files_ref}[@]}}\")"

  local rel src dst entry
  for rel in "${_ifd_files[@]+"${_ifd_files[@]}"}"; do
    src="$source_dir/$rel"
    dst="$output_dir/$rel"
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst" || { say_err "install_files_from_dir: copy failed for: $src"; exit 1; }
    entry="${manifest_prefix}/${rel}"
    eval "${manifest_ref}+=(\"\$entry\")"
  done
}

# Returns every .md basename (without extension) found directly in
# rules/common/. Common rules always install in full, so this is the sole
# source of truth for what "all common rules" means; the interactive body
# and the test suite both read it through this function rather than
# re-globbing $RULES_SOURCE/common themselves.
# Usage: common_rule_basenames RESULT_VAR
#   RESULT_VAR - name of a caller array variable to populate with basenames
common_rule_basenames() {
  local result_var="$1"

  [[ "$result_var" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { say_err "common_rule_basenames: invalid result variable name: $result_var"; exit 1; }

  local _crb_names=()
  local _f
  for _f in "$RULES_SOURCE/common/"*.md; do
    [[ -f "$_f" ]] || continue
    _crb_names+=("$(basename "$_f" .md)")
  done

  eval "${result_var}=(\"\${_crb_names[@]+\${_crb_names[@]}}\")"
}

# Returns the name of every skill folder directly under skills/. This is the
# sole source of truth for which skills can be chosen; the interactive body
# and the test suite both read it through this function.
# Usage: skill_basenames RESULT_VAR
#   RESULT_VAR - name of a caller array variable to populate with skill names
skill_basenames() {
  local result_var="$1"

  [[ "$result_var" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { say_err "skill_basenames: invalid result variable name: $result_var"; exit 1; }

  local _sb_names=()
  local _d
  for _d in "$SKILLS_SOURCE"/*/; do
    [[ -d "$_d" ]] || continue
    _sb_names+=("$(basename "$_d")")
  done

  eval "${result_var}=(\"\${_sb_names[@]+\${_sb_names[@]}}\")"
}

# Copies the selected common rules, language packs and skills into the target
# directories and appends a manifest entry for each file.
# Usage: _install_content rules_target skills_target manifest_ref common_selected_ref lang_selected_ref skills_selected_ref
_install_content() {
  local rules_target="$1"
  local skills_target="$2"
  local manifest_ref="$3"
  local common_selected_ref="$4"
  local lang_selected_ref="$5"
  local skills_selected_ref="$6"

  [[ "$manifest_ref"        =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { say_err "_install_content: invalid manifest_ref variable name: $manifest_ref"               ; exit 1; }
  [[ "$common_selected_ref" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { say_err "_install_content: invalid common_selected_ref variable name: $common_selected_ref" ; exit 1; }
  [[ "$lang_selected_ref"   =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { say_err "_install_content: invalid lang_selected_ref variable name: $lang_selected_ref"     ; exit 1; }
  [[ "$skills_selected_ref" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || { say_err "_install_content: invalid skills_selected_ref variable name: $skills_selected_ref" ; exit 1; }

  local _ic_common_selected _ic_lang_selected _ic_skills_selected
  eval "_ic_common_selected=(\"\${${common_selected_ref}[@]+\${${common_selected_ref}[@]}}\")"
  eval "_ic_lang_selected=(\"\${${lang_selected_ref}[@]+\${${lang_selected_ref}[@]}}\")"
  eval "_ic_skills_selected=(\"\${${skills_selected_ref}[@]+\${${skills_selected_ref}[@]}}\")"

  mkdir -p "$rules_target"

  if (( ${#_ic_common_selected[@]} > 0 )); then
    local common_files=()
    local _item
    for _item in "${_ic_common_selected[@]}"; do
      common_files+=("${_item}.md")
    done
    mkdir -p "$rules_target/common"
    install_files_from_dir "$RULES_SOURCE/common" "$rules_target/common" "rules/common" "$manifest_ref" common_files
    say_ok "installed: ${_ic_common_selected[*]}"
  fi

  if (( ${#_ic_lang_selected[@]} > 0 )); then
    local pick
    for pick in "${_ic_lang_selected[@]}"; do
      local lang_files=()
      local _f
      for _f in "$RULES_SOURCE/$pick/"*.md; do
        [[ -f "$_f" ]] || continue
        lang_files+=("$(basename "$_f")")
      done
      mkdir -p "$rules_target/$pick"
      install_files_from_dir "$RULES_SOURCE/$pick" "$rules_target/$pick" "rules/$pick" "$manifest_ref" lang_files
      say_ok "installed: $pick"
    done
  fi

  if (( ${#_ic_skills_selected[@]} > 0 )); then
    say_info "Installing skills -> $skills_target/"
    mkdir -p "$skills_target"
    local skills_files=()
    local _skill _sf
    for _skill in "${_ic_skills_selected[@]}"; do
      [[ "$_skill" =~ ^[a-zA-Z0-9_-]+$ && -d "$SKILLS_SOURCE/$_skill" ]] || { say_err "unknown skill: $_skill"; exit 1; }
      while IFS= read -r -d '' _sf; do
        skills_files+=("${_sf#"$SKILLS_SOURCE"/}")
      done < <(find "$SKILLS_SOURCE/$_skill" -type f -print0)
    done
    install_files_from_dir "$SKILLS_SOURCE" "$skills_target" "skills" "$manifest_ref" skills_files
    say_ok "installed ${#_ic_skills_selected[@]} skill(s): ${_ic_skills_selected[*]}"
  fi
}

# Runs the deterministic Claude Code install sequence for already-resolved
# selections: installs the selected common rules, language packs, and skills,
# then prunes stale manifest entries and writes the new manifest. Contains no
# prompting; callers (the interactive main body, or a test) resolve selections
# first and pass them in.
#
# Usage: run_claude_install base rules_target skills_target manifest_file manifest_ref common_selected_ref lang_selected_ref skills_selected_ref
#   base                 - the resolved install base path
#   rules_target         - $base/rules
#   skills_target        - $base/skills
#   manifest_file        - path to the manifest file to prune/write
#   manifest_ref         - name of a caller array variable; new entries are appended
#   common_selected_ref  - name of an array variable of selected common rule basenames (no .md)
#   lang_selected_ref    - name of an array variable of selected language pack directory names
#   skills_selected_ref  - name of an array variable of selected skill folder names
#
# Does NOT use local -n; compatible with bash 3.2+.
run_claude_install() {
  local base="$1"
  local rules_target="$2"
  local skills_target="$3"
  local manifest_file="$4"
  local manifest_ref="$5"

  _install_content "$rules_target" "$skills_target" "$manifest_ref" "$6" "$7" "$8"

  prune_stale_manifest_entries "$manifest_file" "$base" "$manifest_ref"
  write_manifest "$manifest_file" "$base" "$manifest_ref"
}

agents_state_dir() {
  local key
  key="$(printf '%s' "$1" | cksum)" || return 1
  printf '%s/.elelem-manifests/%s\n' "$SCRIPT_DIR" "${key%% *}"
}

validate_agents_file() {
  local root="$1" entry="$2" path="$1/$2"
  case "$entry" in
    rules/*/*|skills/*/*) ;;
    *) say_err "unexpected manifest entry $entry"; return 1 ;;
  esac
  case "/$entry/" in
    */../*|*/./*|*//*|*$'\n'*) say_err "unsafe path $entry"; return 1 ;;
  esac
  while [[ "$path" != "$root" ]]; do
    if [[ -L "$path" ]]; then
      say_err "refusing to follow symbolic link $path"
      return 1
    fi
    path="${path%/*}"
    if [[ -e "$path" && ! -d "$path" ]]; then
      say_err "$path is not a directory"
      return 1
    fi
  done
}

check_agents_files() {
  local root="$1" state="$2" crc bytes entry actual
  [[ "$root" == /*/.agents && "$root" != */../* && "$root" != *$'\n'* && ! -L "$root" ]] || {
    say_err "unsafe install base $root"; return 1
  }
  [[ -f "$state/files" ]] || return 0
  [[ "$(head -n 1 "$state/files")" == "$root" ]] || {
    say_err "manifest does not match $root"; return 1
  }
  while read -r crc bytes entry; do
    validate_agents_file "$root" "$entry" || return 1
    [[ -e "$root/$entry" ]] || continue
    if [[ ! -f "$root/$entry" ]] || ! actual="$(cksum < "$root/$entry")" || [[ "$actual" != "$crc $bytes" ]]; then
      say_err "local changes in $root/$entry. Save them and move the file aside before retrying."
      return 1
    fi
  done < <(tail -n +2 "$state/files")
}

physical_directory() {
  local path="$1" suffix="" component
  [[ "$path" == /* && "$path" != *$'\n'* ]] || { say_err "expected an absolute directory: $path"; return 1; }
  while [[ ! -d "$path" ]]; do
    if [[ -e "$path" || -L "$path" || "$path" == */.. ]]; then
      say_err "invalid directory $path"
      return 1
    fi
    component="${path##*/}"
    if [[ -n "$component" && "$component" != . ]]; then suffix="/$component$suffix"; fi
    path="${path%/*}"
    path="${path:-/}"
  done
  path="$(CDPATH= cd -P -- "$path" && pwd -P)" || return 1
  printf '%s%s\n' "${path%/}" "$suffix"
}

guide_path() {
  local directory
  case "$2" in
    project) directory="${1%/*}" ;;
    codex) directory="${CODEX_HOME:-$HOME/.codex}" ;;
    opencode) directory="${XDG_CONFIG_HOME:-$HOME/.config}/opencode" ;;
    *) return 1 ;;
  esac
  directory="$(physical_directory "$directory")" || return 1
  printf '%s/AGENTS.md\n' "$directory"
}

relative_agents_path() {
  local directory="$1" root="$2" prefix=""
  while [[ "$root" != "$directory/"* ]]; do
    directory="${directory%/*}"
    prefix="../$prefix"
  done
  printf '%s%s\n' "$prefix" "${root#"$directory/"}"
}

check_content_links() {
  local tree="$1" file link
  while IFS=: read -r file link; do
    if [[ ! -f "$tree/${file%/*}/${link#](}" ]]; then
      say_err "broken link in $file to ${link#](}"
      return 1
    fi
  done < <(cd "$tree" && find . -type f -name '*.md' -exec grep -HoE '\]\(\.\.?/[^)#]+\.md' {} +)
}

render_agents_block() {
  local tree="$1" relative="$2" directory="$3" file globs heading=0
  printf '%s\n\n' '<!-- elelem:start -->'
  if [[ "$4" == standalone ]]; then printf '# Project Rules\n\n'; fi
  printf 'Resolve links in this section from %s. Resolve links inside a skill from its SKILL.md directory.\n\n' "$directory"
  for file in "$tree"/rules/common/*.md; do
    awk -v rules="$relative/rules/common/" '{
      while (match($0, /\]\(\.\//)) {
        printf "%s%s", substr($0, 1, RSTART+1), rules
        $0=substr($0, RSTART+RLENGTH)
      }
      if (/^#+ /) printf "#"
      print
    }' "$file" || return 1
    printf '\n'
  done
  for file in "$tree"/rules/*/*.md; do
    [[ "$file" == "$tree"/rules/common/* ]] && continue
    if (( ! heading )); then
      printf '## Language Rules\n\nBefore working on a matching file, read and apply every matching rule. Patterns are relative to the project root.\n\n'
      heading=1
    fi
    globs="$(sed -n 's/^globs: *//p' "$file")" || return 1
    [[ -n "$globs" ]] || { say_err "missing globs in $file"; return 1; }
    printf -- '- `%s` [%s](%s)\n' "$globs" "${file#"$tree/rules/"}" "$relative/${file#"$tree/"}"
  done
  printf '\n%s\n' '<!-- elelem:end -->'
}

prepare_guide() {
  local root="$1" state="$2" kind="$3" temp="$4" operation="$5"
  local record="$state/$kind.guide" target created=0 content="" old="" before="" after="" relative directory layout=section
  if [[ "$operation" == install ]]; then
    target="$(guide_path "$root" "$kind")" || return 1
    if [[ -f "$record" && "$(head -n 1 "$record")" != "$target" ]]; then
      say_err "the recorded $kind guide differs from $target. Remove the recorded guide with ./uninstall.sh before changing locations."
      return 1
    fi
  else
    target="$(head -n 1 "$record")" || return 1
  fi
  if [[ -f "$record" ]]; then
    created="$(sed -n '2p' "$record")" || return 1
    old="$(tail -n +3 "$record")" || return 1
  fi
  [[ "$target" == /*/AGENTS.md && "$target" != *$'\n'* && ! -L "$target" ]] || {
    say_err "expected a regular AGENTS.md at $target"; return 1
  }
  directory="${target%/*}"
  if [[ "$operation" == install ]]; then
    if [[ "$kind" == opencode && -f "$SCRIPT_DIR/.elelem-manifest-opencode" &&
          "$(head -n1 "$SCRIPT_DIR/.elelem-manifest-opencode")" -ef "$directory" ]]; then
      say_err "an OpenCode installation already owns files in $directory. Use ./uninstall.sh to remove it before installing shared rules."
      return 1
    fi
    while [[ ! -e "$directory" && -n "$directory" ]]; do directory="${directory%/*}"; done
    [[ -d "$directory" && -w "$directory" ]] || { say_err "cannot write $target"; return 1; }
  fi
  if [[ -e "$target" ]]; then
    if [[ ! -f "$target" || ! -w "$target" ]] || [[ -n "$(find "$target" ! -perm -200 ! -perm -020 ! -perm -002 -print)" ]]; then
      say_err "$target is not a writable file"
      return 1
    fi
    cp -p "$target" "$temp/$kind.output" || return 1
    content="$(cat "$target" && printf x)" || return 1
    content="${content%x}"
  else
    created=1
  fi
  if [[ -f "$record" && -e "$target" ]]; then
    [[ "$old" == *'<!-- elelem:start -->'*'<!-- elelem:end -->' && "$content" == *"$old"* ]] || {
      say_err "managed section changed in $target. Restore it before retrying."; return 1
    }
    before="${content%%"$old"*}"
    after="${content#*"$old"}"
    after="${after#$'\n'}"
  else
    before="$content"
  fi
  if [[ "$before$after" == *'<!-- elelem:'* ]]; then
    say_err "unrecognised or duplicate elelem section in $target"
    return 1
  fi
  printf '%s' "$before" > "$temp/$kind.output" || return 1
  if [[ "$operation" == install ]]; then
    relative="$(relative_agents_path "${target%/*}" "$root")" || return 1
    directory="\`${target%/*}\`"
    if [[ "$kind" == project ]]; then directory="the project directory containing this AGENTS.md"; fi
    if [[ -n "$before" ]]; then printf '\n\n'; fi > "$temp/$kind.block"
    if [[ -z "$before$after" ]]; then layout=standalone; fi
    render_agents_block "$temp/tree" "$relative" "$directory" "$layout" >> "$temp/$kind.block" || return 1
    cat "$temp/$kind.block" >> "$temp/$kind.output" || return 1
    if [[ "$kind" != opencode && -s "${target%/*}/AGENTS.override.md" ]]; then
      say_warn "Codex will use ${target%/*}/AGENTS.override.md instead of $target."
    fi
  elif [[ -n "$before" && -n "$after" && "$before" != *$'\n' && "$after" != $'\n'* ]]; then
    printf '\n' >> "$temp/$kind.output" || return 1
  fi
  printf '%s' "$after" >> "$temp/$kind.output" || return 1
  if [[ "$operation" == install && "$kind" == project ]] && (( $(wc -c < "$temp/$kind.output") > 32768 )); then
    say_err "$target would exceed the default Codex project limit of 32768 bytes. Shorten the guide or select fewer packs."
    return 1
  fi
  printf '%s\n%s\n' "$target" "$created" > "$temp/$kind.guide" || return 1
  if [[ "$operation" == install ]]; then
    cat "$temp/$kind.block" >> "$temp/$kind.guide" || return 1
  fi
}

apply_agents_changes() {
  local root="$1" state="$2" temp="$3" operation="$4"
  shift 4
  local sources=() targets=() stale=() kind entry target source i dir crc bytes attempted=0
  if [[ "$operation" == install ]]; then
    while read -r crc bytes entry; do
      sources+=("$temp/tree/$entry")
      targets+=("$root/$entry")
    done < <(tail -n +2 "$temp/files")
  fi
  for kind in "$@"; do
    target="$(head -n 1 "$temp/$kind.guide")" || return 1
    source="$temp/$kind.output"
    if [[ "$operation" != install && ! -s "$source" && "$(sed -n '2p' "$temp/$kind.guide")" == 1 ]]; then
      source=""
    fi
    targets+=("$target" "$state/$kind.guide")
    sources+=("$source")
    if [[ "$operation" == install ]]; then sources+=("$temp/$kind.guide"); else sources+=(""); fi
  done
  if [[ "$operation" != detach ]]; then
    if [[ -f "$state/files" ]]; then
      while read -r crc bytes entry; do
        [[ ! -e "$temp/tree/$entry" ]] || continue
        targets+=("$root/$entry")
        sources+=("")
        stale+=("${entry%/*}")
      done < <(tail -n +2 "$state/files")
    fi
    targets+=("$state/files")
    if [[ "$operation" == install ]]; then sources+=("$temp/files"); else sources+=(""); fi
  fi

  printf '%s\n' "${targets[@]}" > "$temp/targets" || return 1
  for ((i=0; i<${#targets[@]}; i++)); do
    target="${targets[$i]}"
    source="${sources[$i]}"
    if [[ -f "$target" ]]; then
      cp -p "$target" "$temp/backup.$i" || break
    fi
    attempted=$((i+1))
    if [[ -n "$source" ]]; then
      mkdir -p "${target%/*}" && mv -f "$source" "$target" || break
    else
      rm -f "$target" || break
    fi
  done
  if (( i < ${#targets[@]} )); then
    say_err "could not update $target. Restoring the previous selection."
    local failed=0
    i=$attempted
    while (( i > 0 )); do
      i=$((i-1))
      target="${targets[$i]}"
      if [[ -f "$temp/backup.$i" ]]; then
        mv -f "$temp/backup.$i" "$target" || failed=1
      else
        rm -f "$target" || failed=1
      fi
    done
    if (( failed )); then
      trap - EXIT
      say_err "could not restore every file. Recovery copies and target paths remain in $temp."
    fi
    return 1
  fi
  for dir in "${stale[@]+"${stale[@]}"}"; do
    dir="$root/$dir"
    while [[ "$dir" != "$root" ]] && rmdir "$dir" 2>/dev/null; do dir="${dir%/*}"; done
  done
  if [[ "$operation" == remove ]]; then rmdir "$state" || return 1; fi
  say_ok "updated $root"
}


run_agents_install() (
  local root="$1" requested="$2" temp state kind entry target
  local installed=() guides=()
  state="$(agents_state_dir "$root")" || exit 1
  check_agents_files "$root" "$state" || exit 1
  temp="$(mktemp -d)" || exit 1
  trap "rm -rf $(printf '%q' "$temp")" EXIT
  _install_content "$temp/tree/rules" "$temp/tree/skills" installed "$3" "$4" "$5" > /dev/null || exit 1
  check_content_links "$temp/tree" || exit 1
  printf '%s\n' "$root" > "$temp/files" || exit 1
  for entry in "${installed[@]}"; do
    validate_agents_file "$root" "$entry" || exit 1
    if [[ -e "$root/$entry" ]] && ! cut -d ' ' -f3- "$state/files" 2>/dev/null | grep -Fx "$entry" >/dev/null; then
      say_err "unmanaged file $root/$entry. Move it aside before installing."
      exit 1
    fi
  done
  (cd "$temp/tree" && cksum "${installed[@]}") >> "$temp/files" || exit 1
  for kind in project codex opencode; do
    if [[ "$kind" == "$requested" || -f "$state/$kind.guide" || ( "$requested" == both && "$kind" != project ) ]]; then
      prepare_guide "$root" "$state" "$kind" "$temp" install || exit 1
      guides+=("$kind")
    fi
  done
  local paths=() path
  for kind in "${guides[@]}"; do
    target="$(head -n 1 "$temp/$kind.guide")" || exit 1
    for path in "${paths[@]+"${paths[@]}"}"; do
      if [[ "$path" == "$target" || "$path" -ef "$target" ]]; then
        say_err "the selected guides share the same path at $target"
        exit 1
      fi
    done
    paths+=("$target")
  done
  apply_agents_changes "$root" "$state" "$temp" install "${guides[@]}" || exit 1
)

install_main() {
  if [[ ! -d "$RULES_SOURCE/common" ]]; then
    say_err "$RULES_SOURCE/common does not exist"
    exit 1
  fi

  say_step "elelem installer"
  echo
  echo "Which harness do you want to install for?"
  harness_items=("Claude Code" "Codex" "OpenCode" "Codex and OpenCode")
  singleselect harness_choice harness_items 0

  case "$harness_choice" in
    "Claude Code")
      harness_user_base="$HOME/.claude"
      harness_project_suffix=".claude"
      manifest_file="$SCRIPT_DIR/.elelem-manifest-claude"
      ;;
    Codex|OpenCode|"Codex and OpenCode")
      harness_user_base="$HOME/.agents"
      harness_project_suffix=".agents"
      ;;
    *)
      say_err "unrecognised harness selection: $harness_choice"
      exit 1
      ;;
  esac

  echo
  local install_scope
  resolve_install_base base "$harness_user_base" "$harness_project_suffix" install_scope || return 1
  if [[ "$harness_choice" != "Claude Code" ]]; then
    base="$(physical_directory "${base%/*}")/.agents" || return 1
  fi

  rules_target="$base/rules"
  skills_target="$base/skills"
  manifest_entries=()

  common_rule_basenames common_selected

  lang_dirs=()
  for dir in "$RULES_SOURCE"/*/; do
    name="$(basename "$dir")"
    [[ "$name" == "common" ]] && continue
    if compgen -G "$dir*.md" > /dev/null; then
      lang_dirs+=("$name")
    fi
  done

  lang_selected=()
  if (( ${#lang_dirs[@]} > 0 )); then
    lang_defaults=()
    for _ in "${lang_dirs[@]}"; do
      lang_defaults+=(0)
    done
    echo
    if [[ "$harness_choice" != "Claude Code" ]]; then
      say_info "Codex and OpenCode share selections here. AGENTS.md directs the agent to read matching language rules."
    fi
    say_step "Language packs to install (none selected by default):"
    multiselect lang_selected lang_dirs lang_defaults
  else
    echo
    say_info "No language packs found in $RULES_SOURCE (common-only install)."
  fi

  skills_selected=()
  skill_basenames skill_names
  if (( ${#skill_names[@]} > 0 )); then
    skill_defaults=()
    for _ in "${skill_names[@]}"; do
      skill_defaults+=(1)
    done
    echo
    say_step "Skills to install (all selected by default):"
    multiselect skills_selected skill_names skill_defaults
  else
    echo
    say_info "No skills found in $SKILLS_SOURCE (skipping skills install)."
  fi

  if [[ "$harness_choice" == "Claude Code" ]]; then
    run_claude_install "$base" "$rules_target" "$skills_target" "$manifest_file" manifest_entries common_selected lang_selected skills_selected
    echo "Verify rules inside Claude Code with: /memory"
  else
    local requested=project
    if [[ "$install_scope" == user ]]; then
      case "$harness_choice" in
        Codex) requested=codex ;;
        OpenCode) requested=opencode ;;
        *) requested=both ;;
      esac
    fi
    run_agents_install "$base" "$requested" common_selected lang_selected skills_selected || return 1
  fi
  say_ok "Done."
  echo "Rules:  $rules_target"
  echo "Skills: $skills_target"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then

  if ! { : >/dev/tty; } 2>/dev/null; then
    say_err "this script requires an interactive terminal (/dev/tty is not accessible)."
    exit 1
  fi

  install_main
fi
