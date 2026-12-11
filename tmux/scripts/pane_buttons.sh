#!/bin/sh
# Helpers for the pane buttons in the middle of the status bar (.tmux.conf).
#   pane_buttons.sh stopped PANE_PID   prints 1 if the pane's shell has a stopped job
#   pane_buttons.sh close PANE         quits the pane's foreground program
#
# stopped: a job stopped with Ctrl+Z is a child of the shell in state T. Runs as a #()
# job, so the result shows a moment after the status bar is drawn.
#
# close asks the program to quit the way a user would, so it can still refuse:
#   vim, nvim       :qa, which fails on unsaved changes rather than dropping them
#   claude, codex   Ctrl+C until it is gone: the first presses interrupt a running turn
#                   and clear the input, then two in a row exit
#   pagers, top     q
#   anything else   Ctrl+C
# A shell at its prompt is left alone (the button is hidden then).

case $1 in
    stopped)
        ps -o stat= --ppid "$2" | grep -q '^T' && echo 1
        exit 0 ;;
    close) pane=$2 ;;
    *) echo "usage: $0 stopped PANE_PID | close PANE" >&2; exit 1 ;;
esac

cmd() { tmux display -p -t "$pane" '#{pane_current_command}'; }

case $(cmd) in
    vi|vim|nvim|vimdiff)
        # Ctrl+\ Ctrl+N gets to normal mode from any mode, insert and command line too
        tmux send-keys -t "$pane" C-\\ C-n ':qa' Enter ;;
    claude|codex)
        prog=$(cmd)
        for _ in 1 2 3 4 5 6; do
            [ "$(cmd)" = "$prog" ] || break
            tmux send-keys -t "$pane" C-c
            sleep 0.3
        done ;;
    less|more|most|man|htop|top|btop)
        tmux send-keys -t "$pane" q ;;
    *)
        tmux send-keys -t "$pane" C-c ;;
esac
