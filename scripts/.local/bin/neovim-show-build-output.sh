#!/bin/sh
if [ $# -lt 2 ]; then
    echo "Usage: $(basename "$0") <build cmd> <log target>"
    exit 1
fi

build_cmd="$1"
build_log="$2"

# Remove ANSI escape sequences from the build output.
decolorize()
{
    sed -i 's/\x1b\[[0-9;]*[a-zA-Z]//g' "$build_log"
}

trap decolorize EXIT INT TERM

# Determine the process group ID of this script.
pgid=$(ps -o pgid= $$)

# Determine the window manager context; prefer Sway in case it is installed,
# otherwise fall back to i3.
wm=
if [ -n "${SWAYSOCK:-}" ]; then
    wm=sway
elif [ -n "${I3SOCK:-}" ]; then
    wm=i3
fi

case "$wm" in
    sway)
        wm_msg_executable=swaymsg
        selector=app_id
        terminal_executable="foot -a build_output"
        ;;
    i3)
        wm_msg_executable=i3-msg
        selector=class
        terminal_executable="i3-sensible-terminal -c build_output -e"
        ;;
    *)
        echo "Cannot determine the active window manager" >&2
        exit 1
        ;;
esac

# Close all other build output windows that might still linger in the
# scratchpad.
"${wm_msg_executable}" "[${selector}=\"build_output\"] kill" || true

# Create the build output file; `tail -f` will be executed prior to the build
# command.
touch "$build_log"

# Start a tmux session in a new terminal that shows the tail of the build
# output window, for at most an hour (to be able to bring the build output back
# after the build finishes).
${terminal_executable} tmux -f ~/.tmux.make.conf -L make new-session "neovim-tail-build-output.sh $build_log $pgid" &

# Wait for the build output window to show, such that hiding the build output
# later on will surely succeed.
${wm_msg_executable} -t subscribe '[ "window" ]' -m | grep -q build_output

# Start the build; append output to the build log that indicates the result of
# the build. Then in case the build is successful automatically hide the
# scratchpad output window and decolorize the output for display in Neovim.
{ unbuffer $build_cmd && printf '\nBuild completed successfully 😊' || printf '\nBuild failed 😢'; } > "$build_log" 2>&1

# Hide the build output window.
"${wm_msg_executable}" "[${selector}=\"build_output\"]" scratchpad show
