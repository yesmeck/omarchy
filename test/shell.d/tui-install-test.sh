#!/bin/bash

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

mock_bin="$test_tmp/bin"
prompt_log="$test_tmp/prompts"
mkdir -p "$mock_bin" "$test_tmp/home"

cat >"$mock_bin/gum" <<'SH'
#!/bin/bash

printf '%s\n' "$*" >>"$PROMPT_LOG"

case "$*" in
  *"Name>"*) printf 'Example\n' ;;
  *"Launch Command>"*) printf 'example-command\n' ;;
  *"Window style"*) printf 'float\n' ;;
  *"Icon>"*) printf 'example-icon\n' ;;
esac
SH
chmod +x "$mock_bin/gum"

cat >"$mock_bin/gtk-update-icon-cache" <<'SH'
#!/bin/bash
exit 0
SH
chmod +x "$mock_bin/gtk-update-icon-cache"

PROMPT_LOG="$prompt_log" HOME="$test_tmp/home" PATH="$mock_bin:$PATH" "$ROOT/bin/omarchy-tui-install" >/dev/null

name_prompt_count=$(awk -F'--prompt | --placeholder' 'NF > 1 && tolower($2) ~ /name/ { count++ } END { print count + 0 }' "$prompt_log")
(( name_prompt_count == 1 )) || fail "TUI install only labels the app-name prompt as a name prompt" "$(<"$prompt_log")"
pass "TUI install distinguishes the app-name and icon prompts"
