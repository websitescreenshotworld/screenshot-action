#!/usr/bin/env bash
# Builds the wsw command from the action's inputs and runs it.
# Inputs arrive as environment variables, never pasted into the script, so a value cannot become a command.
set -euo pipefail

if [ -z "${WSW_INSTANT_SNAP_API_KEY:-}" ]; then
  echo "::error::api-key is empty. Add your Instant Snap key as a repository secret and pass it as api-key."
  exit 1
fi

if [ -z "${INPUT_URL:-}" ]; then
  echo "::error::url is empty."
  exit 1
fi

type="${INPUT_TYPE:-screenshot}"
case "$type" in
  screenshot) default_output="screenshot.png" ;;
  pdf) default_output="page.pdf" ;;
  *)
    echo "::error::type must be screenshot or pdf, not '$type'."
    exit 1
    ;;
esac

output="${INPUT_OUTPUT:-}"
if [ -z "$output" ]; then
  output="$default_output"
fi

args=("$type" "$INPUT_URL" "--output" "$output" "--quiet")

if [ -n "${INPUT_FORMAT:-}" ]; then args+=("--format" "$INPUT_FORMAT"); fi
if [ "$type" = "screenshot" ] && [ "${INPUT_FULL_PAGE:-true}" = "true" ]; then args+=("--full-page"); fi
if [ -n "${INPUT_WIDTH:-}" ]; then args+=("--width" "$INPUT_WIDTH"); fi
if [ -n "${INPUT_HEIGHT:-}" ]; then args+=("--height" "$INPUT_HEIGHT"); fi
if [ -n "${INPUT_DEVICE:-}" ]; then args+=("--mobile" "--device" "$INPUT_DEVICE"); fi
if [ -n "${INPUT_COUNTRY:-}" ]; then args+=("--country" "$INPUT_COUNTRY"); fi
if [ -n "${INPUT_HIDE:-}" ]; then args+=("--hide" "$INPUT_HIDE"); fi
if [ "${INPUT_ALLOW_POP_UPS:-false}" = "true" ]; then args+=("--allow-pop-ups"); fi
if [ "${INPUT_ALLOW_ADS:-false}" = "true" ]; then args+=("--allow-ads"); fi

mkdir -p "$(dirname "$output")"

# WSW_ACTION_RUNNER lets the tests replace the real command with a stand-in.
runner="${WSW_ACTION_RUNNER:-npx --yes @websitescreenshotworld/cli@${INPUT_CLI_VERSION:-0.2.2}}"

# shellcheck disable=SC2086
$runner "${args[@]}"

if [ ! -s "$output" ]; then
  echo "::error::The capture finished but '$output' is missing or empty."
  exit 1
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "file=$output" >> "$GITHUB_OUTPUT"
fi

echo "Saved $output"
