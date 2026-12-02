if status is-interactive
    # Commands to run in interactive sessions can go here
    export FZF_DEFAULT_OPTS='--height 100% --layout=reverse --border'
    set -U fish_greeting ""
    set -x GPG_TTY (tty)
    set -x LS_COLORS (cat ~/.zsh/snazzy.txt)
    if [ -e /usr/local/opt/coreutils/libexec/gnubin/ls ]
        alias ls="/usr/local/opt/coreutils/libexec/gnubin/ls --color"
    end

    # ctr-c retains canceled command line
    bind ctrl-c cancel-commandline

    for src in ~/.profile
        [ -e $src ] && bass source $src
    end
    # Set `alias`es as `abbr`s
    for src in ~/.bash_aliases ~/.alias.sh
        [ -e $src ] && cat $src | perl -pe 's/^alias ([^\'\"]*)=/abbr -a $1 /g' | source
    end
    test "$TERM" = xterm-kitty && test "$SESSION_TYPE" != remote/ssh && abbr -a ssh "kitty +kitten ssh"
    if type -q zoxide
        zoxide init fish | source
        function zi_repaint
            zi
            commandline -f repaint
        end
        bind \ed zi_repaint
    end
    if type -q wanna_ls
        function cd
            builtin cd $argv[1]; and wanna_ls;  and ls
        end
    end
    function zip
        command zip $argv[1..-1] -x "*/.DS_Store"
    end

    if type -q lsd
        if type -q wanna_ls
            function cd
                builtin cd $argv[1]; and wanna_ls;  and lsd
            end
        end
        abbr -a ls lsd
        abbr -a la 'lsd -a'
        abbr -a ll 'lsd -lh'
        abbr -a lt 'lsd --tree --depth 2 --ignore-glob node_modules --ignore-glob .git --ignore-glob .cache'
        abbr -a lta 'lsd -a --tree --depth 2 --ignore-glob node_modules --ignore-glob .git --ignore-glob .cache'
    end

    function mkcd
        mkdir -p $argv[1] && cd $argv[1]
    end

    function vicd
        set dst "$(command vifm --choose-dir - $argv[2..-1])"
        if [ -z "$dst" ]
            echo 'Directory picking cancelled/failed'
            return 1
        end
        cd "$dst"
    end
    if type -q ghq
        export GHQ_ROOT="$HOME/projects"
        function ghqcd
            ghq list | eval (__fzfcmd) "$FZF_DEFAULT_OPTS $flags" | read select
            if [ "$select" ]
                builtin cd "$GHQ_ROOT"/"$select"
                commandline -f repaint
            end
        end
        bind \eg ghqcd
        function ghqcode
            ghq list | eval (__fzfcmd) "$FZF_DEFAULT_OPTS $flags" | read select
            if [ "$select" ]
                code "$GHQ_ROOT"/"$select"
            end
        end
    end

    # zsh's push-line
    # https://github.com/fish-shell/fish-shell/issues/6973#issuecomment-1379827312
    function push-line
        set -g __fish_pushed_line (commandline)
        commandline ""
        commandline -f repaint
        function after-next-prompt --on-event fish_postexec
            commandline $__fish_pushed_line
            set -e __fish_pushed_line
            functions --erase after-next-prompt
        end
    end
    # bind ctrl-q to push-line
    bind \cq push-line

    # Copy command line to clip board
    function copy_commandline
        commandline | fish_clipboard_copy
    end
    bind \cx copy_commandline

    # conda and mamba
    for cp in /opt/miniconda3/bin/conda ~/.miniforge3/bin/conda ~/.miniconda/bin/conda ~/.miniconda3/bin/conda ~/miniconda3/bin/conda ~/miniconda/bin/conda
        if [ -e $cp ]
            set -x CONDA_PATH $cp
            break
        end
    end
    function conda-init
        eval $CONDA_PATH "shell.fish" hook $argv | source
    end
    for cp in ~/.mambaforge/bin/conda ~/mambaforge/bin/conda
        if [ -e $cp ]
            set -x MAMBA_PATH $cp
            break
        end
    end
    function mamba-init
        eval $MAMBA_PATH "shell.fish" hook $argv | source
    end

    # tide
    # add `context` to the left prompt
    set -U tide_left_prompt_items context pwd git newline character
    # remove `context` from the left right
    set -U tide_right_prompt_items status cmd_duration jobs direnv bun node python rustc java php pulumi ruby go gcloud kubectl distrobox toolbox terraform aws nix_shell crystal elixir zig time
    if type -q atuin
        atuin init fish --disable-up-arrow | source
    end
    if type -q yazi
        # bind alt+y to yazi
        bind \ey yazi
    end
    if type -q vifm
        # bind alt+v to vifm
        bind \ev vifm
    end
    if type -q tmux
        if type -q fzf
            function tmux_attach_or_new
                set -l sessions (command tmux list-sessions -F '#{session_name}' 2>/dev/null)

                # When inside tmux, hide the current session from the list
                if set -q TMUX
                    set -l current (command tmux display-message -p '#S')
                    set sessions (string match -v -- $current $sessions)
                end

                set -l selected (
                printf '%s\n' $sessions "[New Session]" |
                fzf --prompt="tmux session> "
                )

                if test -z "$selected"
                    commandline -f repaint
                    return
                end

                if set -q TMUX
                    # Already inside tmux: switch instead of attach
                    if test "$selected" = "[New Session]"
                        set selected (command tmux new-session -d -P -F '#{session_name}')
                    end
                    command tmux switch-client -t "$selected"
                else
                    if test "$selected" = "[New Session]"
                        command tmux new-session
                    else
                        command tmux attach-session -t "$selected"
                    end
                end

                commandline -f repaint
            end
        else
            function tmux_attach_or_new
                if set -q TMUX
                    # tmux's built-in interactive session picker
                    command tmux choose-tree -s
                else
                    command tmux attach 2>/dev/null; or command tmux
                end
            end
        end

        bind \et tmux_attach_or_new
    end
end
