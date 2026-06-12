#!/bin/sh
set -u

log_file="repro-fail-debug.log"

env -u FORCE_COLOR -u NO_COLOR \
  EXPO_DEBUG=1 \
  EXPO_NO_DOTENV=1 \
  EXPO_NO_TELEMETRY=1 \
  NODE_ENV=production \
  expo export --output-dir dist --source-maps --dump-assetmap --platform android --clear \
  >"$log_file" 2>&1

status=$?

tail -n 80 "$log_file"
printf '\nFull debug log: %s\n' "$log_file"

exit "$status"
