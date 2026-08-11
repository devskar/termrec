# termrec hook for bash.
#
# Source it from ~/.bashrc:
#   source /path/to/termrec/shell/bash/termrec.bash
#
# Emits OSC 777 markers so termrec can reconstruct a command-aware transcript:
#   \033]777;termrec;command;<command>\007  before a command runs
#   \033]777;termrec;prompt\007            before a new prompt is drawn

# True when running inside a termrec recording. TERMREC_ACTIVE is exported
# by the `script` process that termrec spawns, so the hook stays inert in a
# normal shell.
termrec_active() {
    [[ -n "$TERMREC_ACTIVE" ]]
}

# Before each command line. bash has no preexec hook, so a DEBUG trap is
# armed in _termrec_precmd and fired once, just before the first command of a
# line. The command text comes from history so a compound line like `a; b`
# stays a single section.
_termrec_preexec() {
    [[ -n "$_termrec_armed" ]] || return
    [[ "$BASH_COMMAND" == "_termrec_precmd" ]] && return

    _termrec_armed=

    termrec_active || return

    local command
    command="$(history 1 2>/dev/null | sed 's/^[[:space:]]*[0-9]*[[:space:]]*//')"
    [[ -n "$command" ]] || return

    printf '\033]777;termrec;command;%s\007' "$command"
}

# Before each prompt is drawn — the end of the previous command cycle. Also
# re-arms the DEBUG trap for the next line.
_termrec_precmd() {
    termrec_active || return

    printf '\033]777;termrec;prompt\007'
    _termrec_armed=1
}

trap '_termrec_preexec' DEBUG
PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND;}_termrec_precmd"

# Marks that the termrec support hook is enabled in this shell.
export TERMREC_SUPPORT_ENABLED=1
