#!/usr/bin/env bash
set -euo pipefail
in="$1"; out="$2"
tmp="$(mktemp)"
{
  echo "// generated - do not edit"
  echo "#pragma once"
  echo "#define GEN_STRINGS(X) \\"
  while IFS='=' read -r k v; do
    [[ -z "$k" || "$k" == \#* ]] && continue
    if [[ ! "$k" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
      echo "invalid key: $k" >&2; exit 1
    fi
    v=${v//\\/\\\\}
    v=${v//\"/\\\"}
    printf '    X(STR_%s, "%s") \\\n' "$k" "$v"
  done < "$in"
  echo
} > "$tmp"
# only touch the header if the content changed (avoids needless rebuilds)
cmp -s "$tmp" "$out" && rm "$tmp" || mv "$tmp" "$out"
