#!/usr/bin/env fish
set -l current (command tmux display-message -p '#{session_name}')
set -l client (command tmux display-message -p '#{client_name}')

set -l sessions (command tmux list-sessions -F '#{session_name}' 2>/dev/null)
set sessions (string match -v -- $current $sessions)

set -l selected (printf '%s\n' $sessions "[New Session]" | fzf --prompt="tmux session> ")
test -z "$selected"; and exit 0

if test "$selected" = "[New Session]"
    set selected (command tmux new-session -d -P -F '#{session_name}')
end
command tmux switch-client -c $client -t "$selected"
