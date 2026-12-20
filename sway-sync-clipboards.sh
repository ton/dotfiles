#!/usr/bin/env bash

# Sync CLIPBOARD -> PRIMARY
wl-paste --type text --watch bash -c '
  clip=$(wl-paste --no-newline 2>/dev/null)
  prim=$(wl-paste --primary --no-newline 2>/dev/null)
  if [ -n "$clip" ] && [ "$clip" != "$prim" ]; then
    printf "%s" "$clip" | wl-copy --primary
  fi
' &

# Sync PRIMARY -> CLIPBOARD
wl-paste --primary --type text --watch bash -c '
  prim=$(wl-paste --primary --no-newline 2>/dev/null)
  clip=$(wl-paste --no-newline 2>/dev/null)
  if [ -n "$prim" ] && [ "$prim" != "$clip" ]; then
    printf "%s" "$prim" | wl-copy
  fi
' &

wait
