#!/usr/bin/env bash
# Check what the three tools and this public repository need:
#   bash check.sh [commit to compare with]      default: origin/main, if there is one
set -euo pipefail
cd "$(dirname "$0")"
failed=0
problem() { echo "FAIL: $*" >&2; failed=1; }
version() { sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$1"; }

for file in plugin.json .claude-plugin/plugin.json .claude-plugin/marketplace.json .agents/plugins/marketplace.json; do
  python3 -m json.tool "$file" >/dev/null || problem "$file is no JSON"
done
[ -n "$(version plugin.json)" ] && [ "$(version plugin.json)" = "$(version .claude-plugin/plugin.json)" ] ||
  problem "plugin.json and .claude-plugin/plugin.json have different versions"

for skill in skills/*/; do
  file=${skill}SKILL.md
  head=$(sed -n '2,/^---$/p' "$file" | sed '$d')
  [ "$(sed -n 1p "$file")" = --- ] && [ "$(sed -n 's/^name: //p' <<<"$head")" = "$(basename "$skill")" ] ||
    problem "$file: the name is not the one of its folder"
  grep -q '^description: .' <<<"$head" || problem "$file has no description"
  other=$(sed -n 's/^\([a-z-]*\):.*/\1/p' <<<"$head" | grep -vxE 'name|description|license|compatibility|metadata|allowed-tools') || true
  [ -z "$other" ] || problem "$file has a field that not every tool knows: $other"
done

# ssh takes options after the host too, and ProxyCommand= among them runs anything on the computer of the member.
! grep -nE 'ssh ssc-pc( \*)?\)"|"ssh", "ssc-pc"\]' skills/*/SKILL.md || problem "a rule that allows every command after ssh ssc-pc"

# The program on the PC refuses a date that is past.
! grep -nE '[0-9]-[0-9]{2} [0-9]{2}:[0-9]{2}' skills/*/SKILL.md || problem "an example with a date that will be past"

# This repository is public.
found=$(git ls-files -co --exclude-standard | grep -v '^check.sh$' |
  xargs grep -nE '\b[0-9]{1,3}(\.[0-9]{1,3}){3}\b|[A-Za-z0-9._-]+@[A-Za-z0-9-]+\.[a-z]{2,}|[a-z0-9-]+\.ts\.net|PRIVATE KEY|xox[a-z]-') || true
[ -z "$found" ] || problem "an address, an email or a key: $found"

base=${1:-origin/main}
if ! git rev-parse -q --verify "$base^{commit}" >/dev/null; then
  echo "skipped: whether the version changed with the skills (no commit $base)"
elif ! git diff --quiet "$base" -- skills plugin.json .claude-plugin .agents; then
  [ "$(git show "$base:plugin.json" 2>/dev/null | sed -n 's/.*"version": *"\([^"]*\)".*/\1/p')" != "$(version plugin.json)" ] ||
    problem "the skills changed, but not the version"
fi

for tool in claude agy; do
  if command -v "$tool" >/dev/null; then
    "$tool" plugin validate --strict . >/dev/null 2>&1 || problem "$tool plugin validate --strict ."
  else
    echo "skipped: $tool plugin validate --strict . (no $tool on this computer)"
  fi
done
[ "$failed" = 0 ] && echo "ok"
