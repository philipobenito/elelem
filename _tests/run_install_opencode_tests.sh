#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$REPO_ROOT/uninstall.sh"

singleselect() {
  case "$1" in
    harness_choice) harness_choice="$harness" ;;
    scope_choice) scope_choice="$scope" ;;
    *) exit 2 ;;
  esac
}

multiselect() {
  case "$1" in
    lang_selected) lang_selected=("${languages[@]+"${languages[@]}"}") ;;
    skills_selected) skills_selected=("${skills[@]+"${skills[@]}"}") ;;
    confirm_selected) confirm_selected=("Proceed with removal") ;;
    *) exit 2 ;;
  esac
}

install_selection() (
  install_main <<< "$project"
)

check_links() {
  local file ref target count=0
  for file in "$@"; do
    while IFS= read -r ref; do
      target="${file%/*}/${ref%#*}"
      [[ -f "$target" ]] || { echo "Broken link in $file to $ref"; return 1; }
      if [[ "$ref" == *#* ]]; then
        grep '^#' "$target" | sed -E 's/^#+ //; s/ /-/g' | tr '[:upper:]' '[:lower:]' | grep -Fx "${ref#*#}" >/dev/null
      fi
      count=$((count+1))
    done < <(grep -oE '\]\([^)]*\.md(#[^)]*)?\)' "$file" | sed 's/^](//; s/)$//')
  done
  (( count > 0 ))
}

project_installs_common_text_and_matching_pack_index() {
  mkdir -p "$project/.opencode"
  printf '%s\n' '{"instructions":[".opencode/rules/team.md"]}' > "$root/original"
  cp "$root/original" "$project/.opencode/opencode.json"
  install_selection
  cmp "$root/original" "$project/.opencode/opencode.json"
  [[ ! -e "$project/.opencode/AGENTS.md" ]]
  local rule embedded
  embedded="$(sed -e 's/^##/#/' -e 's|](\.agents/rules/common/|](./|g' "$guide")"
  for rule in "$REPO_ROOT"/rules/common/*.md; do
    [[ "$embedded" == *"$(cat "$rule")"* ]]
  done
  grep -qF '.agents/rules/python/coding-style.md' "$guide"
  ! grep -qF '## Type Hints' "$guide" || exit 1
  [[ ! -e "$base/rules/rust" ]]
  diff -r "$REPO_ROOT/skills" "$base/skills"
  check_links "$guide" "$base"/skills/*/*.md
  uninstall_main
  cmp "$root/original" "$project/.opencode/opencode.json"
}

codex_all_packs_fit_and_resolve_from_a_different_working_directory() {
  harness=Codex
  languages=(go javascript markdown php python rust typescript)
  install_selection
  (( $(wc -c < "$guide") <= 32768 ))
  local file globs
  for file in "$REPO_ROOT"/rules/*/*.md; do
    [[ "$file" == */common/* ]] && continue
    globs="$(sed -n 's/^globs: //p' "$file")"
    grep -F "](.agents/${file#"$REPO_ROOT/"})" "$guide" | grep -F "\`$globs\`" >/dev/null
  done
  cd "$root"
  check_links "$guide" "$base/skills/work-tdd/SKILL.md"
  cmp "$base/skills/work-tdd/../../rules/common/testing.md" "$REPO_ROOT/rules/common/testing.md"
}

reinstall_replaces_only_the_managed_section_and_prunes_deselections() {
  printf 'Keep this text without a final newline' > "$guide"
  install_selection
  printf 'User footer\n' >> "$guide"
  printf 'User file\n' > "$base/skills/design-review/notes.md"
  harness=Codex
  skills=(design-handoff)
  languages=()
  install_selection
  [[ $(grep -cF 'Before acting or proposing a solution' "$guide") == 1 ]]
  [[ ! -e "$base/rules/python" && ! -e "$base/skills/design-review/SKILL.md" ]]
  [[ -e "$base/skills/design-handoff/per-system-persistence.md" ]]
  ! grep -qF 'rules/python' "$guide" || exit 1
  uninstall_main
  printf 'Keep this text without a final newline\nUser footer\n' > "$root/expected"
  cmp "$root/expected" "$guide"
  [[ ! -e "$base/skills/design-handoff" && -f "$base/skills/design-review/notes.md" ]]
}

user_guides_share_files_until_last_removal() {
  scope=user
  harness=Codex
  local codex="$CODEX_HOME/AGENTS.md" opencode="$XDG_CONFIG_HOME/opencode/AGENTS.md"
  mkdir -p "$CODEX_HOME"
  printf 'Individual notes\n\n' > "$root/original"
  cp "$root/original" "$codex"
  install_selection
  grep -qF '.agents/rules/python/testing.md' "$codex"
  [[ ! -e "$opencode" ]]
  harness=OpenCode
  languages=(rust)
  install_selection
  for file in "$codex" "$opencode"; do
    grep -qF '.agents/rules/rust/testing.md' "$file"
    check_links "$file"
  done
  check_links "$HOME"/.agents/skills/*/*.md
  multiselect() { confirm_selected=(); if [[ "$kind" == codex ]]; then confirm_selected=("Proceed with removal"); fi; }
  uninstall_main
  cmp "$codex" "$root/original"
  [[ -e "$opencode" && -f "$HOME/.agents/skills/work-tdd/SKILL.md" ]]
  multiselect() { confirm_selected=("Proceed with removal"); }
  uninstall_main
  [[ ! -e "$opencode" && ! -e "$HOME/.agents/skills/work-tdd/SKILL.md" ]]
}

both_default_user_guides_preserve_configurations() {
  scope=user
  harness="Codex and OpenCode"
  unset CODEX_HOME XDG_CONFIG_HOME
  local codex="$HOME/.codex" opencode="$HOME/.config/opencode"
  mkdir -p "$codex" "$opencode"
  echo '# Local settings' > "$root/toml"
  echo '{ /* personal */ }' > "$root/jsonc"
  cp "$root/toml" "$codex/config.toml"
  cp "$root/jsonc" "$opencode/opencode.jsonc"
  install_selection
  cmp "$root/toml" "$codex/config.toml"
  cmp "$root/jsonc" "$opencode/opencode.jsonc"
  check_links "$codex/AGENTS.md"
  check_links "$opencode/AGENTS.md"
  uninstall_main
  cmp "$root/toml" "$codex/config.toml"
  cmp "$root/jsonc" "$opencode/opencode.jsonc"
  [[ ! -e "$opencode/opencode.json" && ! -e "$codex/AGENTS.md" && ! -e "$opencode/AGENTS.md" ]]
}

edits_inside_a_managed_section_are_preserved() {
  install_selection
  sed 's/^## Ambiguity$/## Local Changes/' "$guide" > "$root/edited"
  cp "$root/edited" "$guide"
  if install_selection; then exit 1; fi
  if uninstall_main; then exit 1; fi
  cmp "$root/edited" "$guide"
  [[ -e "$base/rules/common/ambiguity.md" ]]
}

separate_projects_remain_uninstallable() {
  install_selection
  project="$root/second"
  mkdir "$project"
  install_selection
  [[ -f "$guide" && -f "$project/AGENTS.md" ]]
  uninstall_main
  [[ ! -e "$guide" && ! -e "$project/AGENTS.md" && ! -e "$base/rules" && ! -e "$project/.agents/rules" ]]
}

broken_skill_link_prevents_installation() {
  SKILLS_SOURCE="$root/source"
  mkdir -p "$SKILLS_SOURCE/example"
  printf 'See [testing](../../rules/missing.md#heading).\n' > "$SKILLS_SOURCE/example/SKILL.md"
  skills=(example)
  if install_selection; then exit 1; fi
  [[ ! -e "$guide" && ! -e "$base" ]]
}

unusable_second_guide_leaves_no_partial_install() {
  scope=user
  harness="Codex and OpenCode"
  mkdir -p "$XDG_CONFIG_HOME"
  touch "$XDG_CONFIG_HOME/opencode"
  if install_selection; then exit 1; fi
  [[ ! -e "$CODEX_HOME/AGENTS.md" && ! -e "$HOME/.agents" ]]
}

existing_opencode_manifest_cannot_delete_a_shared_guide() {
  scope=user
  local native="$XDG_CONFIG_HOME/opencode"
  mkdir -p "$native"
  echo 'Already installed' > "$native/AGENTS.md"
  printf '%s\nAGENTS.md\n' "$native" > "$SCRIPT_DIR/.elelem-manifest-opencode"
  XDG_CONFIG_HOME="$XDG_CONFIG_HOME/"
  if install_selection; then exit 1; fi
  [[ "$(cat "$native/AGENTS.md")" == 'Already installed' && ! -e "$HOME/.agents" ]]
}

unowned_skill_blocks_install_before_any_writes() {
  mkdir -p "$base/skills/work-tdd"
  echo mine > "$base/skills/work-tdd/SKILL.md"
  if install_selection; then exit 1; fi
  [[ "$(cat "$base/skills/work-tdd/SKILL.md")" == mine && ! -e "$guide" && ! -e "$base/rules" ]]
}

linked_content_directory_cannot_redirect_the_install() {
  mkdir "$root/outside" "$base"
  ln -s "$root/outside" "$base/rules"
  if install_selection; then exit 1; fi
  [[ ! -e "$root/outside/common" && ! -e "$guide" ]]
}

oversized_project_guide_leaves_the_project_intact() {
  printf '%032768d' 1 > "$guide"
  if install_selection; then exit 1; fi
  [[ ! -e "$base" && $(wc -c < "$guide" | tr -d ' ') == 32768 ]]
}

damaged_markers_protect_user_text() {
  printf 'Notes\n<!-- elelem:start -->\nDo not remove\n' > "$guide"
  if install_selection; then exit 1; fi
  grep -q 'Do not remove' "$guide"
  [[ ! -e "$base" ]]
}

modified_files_are_protected_on_reinstall_and_removal() {
  install_selection
  echo edited > "$base/rules/common/testing.md"
  if install_selection; then exit 1; fi
  if uninstall_main; then exit 1; fi
  [[ "$(cat "$base/rules/common/testing.md")" == edited && -f "$guide" ]]
}

removed_source_files_are_pruned_from_a_selected_skill() {
  SKILLS_SOURCE="$root/source"
  skills=(example)
  mkdir -p "$SKILLS_SOURCE/example"
  echo test > "$SKILLS_SOURCE/example/SKILL.md"
  echo obsolete > "$SKILLS_SOURCE/example/old.txt"
  install_selection
  cmp "$SKILLS_SOURCE/example/old.txt" "$base/skills/example/old.txt"
  mv "$SKILLS_SOURCE/example/old.txt" "$SKILLS_SOURCE/example/new.txt"
  install_selection
  [[ ! -e "$base/skills/example/old.txt" ]]
  cmp "$SKILLS_SOURCE/example/new.txt" "$base/skills/example/new.txt"
}

guide_links_resolve_through_aliased_directories() {
  scope=user
  harness="Codex and OpenCode"
  mkdir -p "$root/real/config/nested" "$root/custom"
  ln -s "$root/real/config/nested" "$CODEX_HOME"
  CODEX_HOME="$CODEX_HOME/"
  XDG_CONFIG_HOME="$XDG_CONFIG_HOME/"
  install_selection
  check_links "$CODEX_HOME/AGENTS.md"
  check_links "$XDG_CONFIG_HOME/opencode/AGENTS.md"
}

two_guide_names_cannot_own_the_same_file() {
  scope=user
  harness="Codex and OpenCode"
  mkdir -p "$XDG_CONFIG_HOME/opencode"
  ln -s "$XDG_CONFIG_HOME/opencode" "$CODEX_HOME"
  if install_selection; then exit 1; fi
  [[ ! -e "$HOME/.agents" && ! -e "$CODEX_HOME/AGENTS.md" ]]
}

changed_profile_cannot_silently_update_the_old_location() {
  scope=user
  harness=Codex
  local first="$CODEX_HOME/AGENTS.md"
  install_selection
  CODEX_HOME="$root/second-profile"
  languages=(rust)
  if install_selection; then exit 1; fi
  grep -qF 'rules/python' "$first"
  [[ ! -e "$CODEX_HOME/AGENTS.md" && ! -e "$HOME/.agents/rules/rust" ]]
  uninstall_main
  [[ ! -e "$first" ]]
}

read_only_second_guide_preserves_both_targets_and_allows_retry() {
  scope=user
  harness="Codex and OpenCode"
  mkdir -p "$XDG_CONFIG_HOME/opencode"
  local second="$XDG_CONFIG_HOME/opencode/AGENTS.md"
  echo 'Personal notes' > "$second"
  chmod 444 "$second"
  if install_selection; then exit 1; fi
  printf 'Personal notes\n' | cmp - "$second"
  [[ ! -e "$HOME/.agents" && ! -e "$CODEX_HOME/AGENTS.md" ]]
  chmod 644 "$second"
  install_selection
  grep -qF 'Personal notes' "$second"
  check_links "$second"
}

failed_second_guide_write_restores_the_installed_selection() {
  scope=user
  harness="Codex and OpenCode"
  install_selection
  cp "$CODEX_HOME/AGENTS.md" "$root/original"
  cp "$XDG_CONFIG_HOME/opencode/AGENTS.md" "$root/second"
  languages=(rust)
  skills=(work-tdd)
  local failed_write=0
  mv() {
    if [[ "${!#}" == */opencode/AGENTS.md && "$failed_write" == 0 ]]; then
      failed_write=1
      printf 'partial write' > "${!#}"
      return 1
    fi
    command mv "$@"
  }
  if install_selection; then exit 1; fi
  unset -f mv
  cmp "$root/original" "$CODEX_HOME/AGENTS.md"
  cmp "$root/second" "$XDG_CONFIG_HOME/opencode/AGENTS.md"
  [[ ! -e "$HOME/.agents/rules/rust/testing.md" && -f "$HOME/.agents/rules/python/testing.md" ]]
  [[ -f "$HOME/.agents/skills/design-dialogue/SKILL.md" ]]
  install_selection
  [[ -f "$HOME/.agents/rules/rust/testing.md" && ! -e "$HOME/.agents/rules/python/testing.md" ]]
}

home_can_be_a_project_without_installing_a_user_guide() {
  HOME="$(cd "$HOME" && pwd -P)"
  project="$HOME"
  harness=Codex
  install_selection
  [[ -f "$HOME/AGENTS.md" && ! -f "$CODEX_HOME/AGENTS.md" ]]
  check_links "$HOME/AGENTS.md"
}

run_case() (
  set -e
  root="$(mktemp -d)"
  trap 'rm -rf "$root"' EXIT
  export HOME="$root/home" CODEX_HOME="$root/custom/codex" XDG_CONFIG_HOME="$root/custom/xdg"
  SCRIPT_DIR="$root/installer"
  project="$root/project with spaces"
  mkdir -p "$SCRIPT_DIR" "$project" "$HOME"
  guide="$project/AGENTS.md"
  base="$project/.agents"
  scope=project
  harness=OpenCode
  languages=(python)
  skill_basenames skills
  "$1"
)

passed=0
failed=0
for test in project_installs_common_text_and_matching_pack_index \
  codex_all_packs_fit_and_resolve_from_a_different_working_directory \
  reinstall_replaces_only_the_managed_section_and_prunes_deselections \
  user_guides_share_files_until_last_removal separate_projects_remain_uninstallable \
  both_default_user_guides_preserve_configurations edits_inside_a_managed_section_are_preserved \
  broken_skill_link_prevents_installation unusable_second_guide_leaves_no_partial_install \
  existing_opencode_manifest_cannot_delete_a_shared_guide \
  unowned_skill_blocks_install_before_any_writes linked_content_directory_cannot_redirect_the_install \
  oversized_project_guide_leaves_the_project_intact damaged_markers_protect_user_text \
  removed_source_files_are_pruned_from_a_selected_skill guide_links_resolve_through_aliased_directories \
  two_guide_names_cannot_own_the_same_file changed_profile_cannot_silently_update_the_old_location \
  read_only_second_guide_preserves_both_targets_and_allows_retry home_can_be_a_project_without_installing_a_user_guide \
  failed_second_guide_write_restores_the_installed_selection \
  modified_files_are_protected_on_reinstall_and_removal; do
  set +e
  output="$(run_case "$test" 2>&1)"
  result=$?
  set -e
  if (( result == 0 )); then
    echo "[PASS] $test"
    passed=$((passed+1))
  else
    echo "[FAIL] $test"
    echo "$output"
    failed=$((failed+1))
  fi
done
echo "$passed/$((passed+failed)) tests passed"
(( failed == 0 ))
