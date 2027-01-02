#!/bin/bash
# Moves the real X11 pointer smoothly, so a screen recording shows it.
#   mouse.sh click X Y | drag X0 Y0 X1 Y1 | keys KEY...
unset LD_LIBRARY_PATH          # MATLAB's own libraries break the system's xdotool
glide() {                      # x0 y0 x1 y1 pixels-per-second
    awk -v x0="$1" -v y0="$2" -v x1="$3" -v y1="$4" -v v="$5" 'BEGIN {
        n = int(sqrt((x1-x0)^2 + (y1-y0)^2)/v*60); if (n < 10) n = 10
        for (i = 1; i <= n; i++) { s = i/n; s = s*s*(3-2*s)
            printf "mousemove %d %d\nsleep 0.016\n", x0+(x1-x0)*s+.5, y0+(y1-y0)*s+.5 } }' | xdotool -
}
from() { eval "$(xdotool getmouselocation --shell)"; }
case "$1" in
    click) from; glide "$X" "$Y" "$2" "$3" 800; sleep .2; xdotool mousedown 1; sleep .08; xdotool mouseup 1 ;;
    drag)  from; glide "$X" "$Y" "$2" "$3" 800; sleep .3; xdotool mousedown 1; sleep .2
           glide "$2" "$3" "$4" "$5" 180; sleep .2; xdotool mouseup 1 ;;
    keys)  shift; for k in "$@"; do xdotool key "$k"; sleep .18; done ;;
esac
