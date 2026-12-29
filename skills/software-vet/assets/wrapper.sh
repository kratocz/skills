#!/bin/bash
# Starts <program> confined by profile.sb, which lies next to this file.
set -euo pipefail
self=$(/usr/bin/readlink -f "$0")
root=$(/usr/bin/readlink -f "$HOME/Library/Application Support/<Program>/current")
data="$HOME/Library/Application Support/<Program>-data"

# Keep only the variables the program needs; everything else may hold a token.
for name in $(compgen -e); do
  case $name in
    HOME | PATH | TMPDIR | LANG | LC_ALL | USER) ;;
    *) unset "$name" ;;
  esac
done

mkdir -p "$data"
tmp=$(/usr/bin/readlink -f "${TMPDIR:-$(/usr/bin/getconf DARWIN_USER_TEMP_DIR)}")
cache=$(/usr/bin/readlink -f "$(/usr/bin/getconf DARWIN_USER_CACHE_DIR)")
cd "$root" # the caller's directory may be closed to the sandbox

exec /usr/bin/sandbox-exec -D HOME="$HOME" -D ROOT="$root" -D DATA="$data" \
  -D TMP="$tmp" -D CACHE="$cache" -f "$(dirname "$self")/profile.sb" \
  "$root/bin/<program>" "$@"
