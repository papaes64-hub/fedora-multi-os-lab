#!/usr/bin/env bash
# Run one foreground command in an existing Xfce/X11 session.
set -eu
if (( $# == 0 )); then
  echo "Usage: bash $0 COMMAND [ARGS...]" >&2
  exit 2
fi
if [[ ${XDG_SESSION_TYPE:-} != x11 || ${XDG_CURRENT_DESKTOP:-} != *XFCE* ]]; then
  echo 'Expected Xfce on X11.' >&2
  exit 2
fi
xf() { LC_ALL=C xfconf-query -c xfwm4 -p /general/use_compositing "$@"; }
old=$(xf)
case "$old" in
  true)
    trap 'xf -s true || echo "Restore manually: xfconf-query -c xfwm4 -p /general/use_compositing -s true" >&2' EXIT
    xf -s false
    ;;
  false) ;;
  *) echo 'Unknown compositor state.' >&2; exit 1 ;;
esac
[[ $(xf) == false ]] || exit 1
"$@"
