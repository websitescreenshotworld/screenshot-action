#!/usr/bin/env bash
# Checks the command capture.sh builds, with a stand-in for the real wsw command. No capture is made.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/fake-wsw" <<'F'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$FAKE_ARGS_FILE"
out=""
while [ $# -gt 0 ]; do
  if [ "$1" = "--output" ]; then out="$2"; fi
  shift
done
[ "${FAKE_WRITE:-yes}" = "yes" ] && printf 'x' > "$out"
exit 0
F
chmod +x "$tmp/fake-wsw"

fail=0
check() {
  local name="$1" expected="$2"
  local got
  got="$(tr '\n' ' ' < "$tmp/args" | sed 's/ $//')"
  if [ "$got" = "$expected" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name"
    echo "  expected: $expected"
    echo "  got:      $got"
    fail=1
  fi
}

run() {
  rm -rf "$tmp"/*.png "$tmp"/*.pdf "$tmp/shots"
  ( cd "$tmp" && env -i PATH="$PATH" FAKE_ARGS_FILE="$tmp/args" WSW_ACTION_RUNNER="$tmp/fake-wsw" \
      WSW_INSTANT_SNAP_API_KEY="test" "$@" bash "$here/capture.sh" > "$tmp/out" 2>&1 )
}

run INPUT_URL="https://example.com/"
check "defaults" "screenshot https://example.com/ --output screenshot.png --quiet --full-page"

run INPUT_URL="https://example.com/" INPUT_TYPE="pdf" INPUT_FORMAT="document_pdf"
check "pdf" "pdf https://example.com/ --output page.pdf --quiet --format document_pdf"

run INPUT_URL="https://example.com/" INPUT_FULL_PAGE="false" INPUT_DEVICE="Pixel 7" INPUT_COUNTRY="gb" \
    INPUT_HIDE=".banner,.chat" INPUT_ALLOW_POP_UPS="true" INPUT_OUTPUT="shots/home.png"
check "options" "screenshot https://example.com/ --output shots/home.png --quiet --mobile --device Pixel 7 --country gb --hide .banner,.chat --allow-pop-ups"

run INPUT_URL='https://example.com/?a=1;echo hacked' 
check "a url is one argument" "screenshot https://example.com/?a=1;echo hacked --output screenshot.png --quiet --full-page"

if run INPUT_URL="https://example.com/" INPUT_TYPE="video"; then echo "FAIL unknown type accepted"; fail=1; else echo "ok   unknown type refused"; fi
if ( cd "$tmp" && env -i PATH="$PATH" INPUT_URL="https://example.com/" bash "$here/capture.sh" > /dev/null 2>&1 ); then echo "FAIL empty key accepted"; fail=1; else echo "ok   empty key refused"; fi
if run INPUT_URL="https://example.com/" FAKE_WRITE="no"; then echo "FAIL missing file accepted"; fail=1; else echo "ok   missing file refused"; fi

exit $fail
