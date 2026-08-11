# Shell hooks and Starship

termrec splits a recording into per-command sections using markers that a
small shell hook injects into the session. This guide covers installing the
hooks, the environment variables they use, and how to show a recording
indicator in your Starship prompt.

## Environment variables

termrec exports three variables into a recording session:

| Variable | Meaning |
| -------- | ------- |
| `TERMREC_ACTIVE` | Set to `1` while a recording is running. The hooks guard on this, so they do nothing outside a recording. |
| `TERMREC_RECORDING_NAME` | The recording's name, for external tools (e.g. a prompt indicator). |
| `TERMREC_SUPPORT_ENABLED` | Set by the hooks themselves. `termrec run` refuses to start until a hook is installed. |

## Installing a hook

Add one `source` line to your shell's startup file:

**bash** — `~/.bashrc`:

```sh
source /path/to/termrec/shell/bash/termrec.bash
```

**zsh** — `~/.zshrc`:

```sh
source /path/to/termrec/shell/zsh/termrec.zsh
```

**fish** — `~/.config/fish/config.fish`:

```fish
source /path/to/termrec/shell/fish/termrec.fish
```

The hook is inert outside a recording: it only emits markers when
`TERMREC_ACTIVE` is set, and it exports `TERMREC_SUPPORT_ENABLED=1` so
`termrec run` knows it's available. Each hook works through the shell's
preexec/precmd mechanism (the `DEBUG` trap and `PROMPT_COMMAND` for bash) — see
[`CONTRIBUTING.md`](../CONTRIBUTING.md#command-boundaries-via-osc-777-markers)
for the details.

## Starship

While a recording is running, `TERMREC_RECORDING_NAME` holds the session's
name. Add a custom module to `~/.config/starship.toml` to surface it:

```toml
[custom.termrec]
command = "echo '[ON AIR] $TERMREC_RECORDING_NAME'"
when = """ test "$TERMREC_ACTIVE" = "1" """
```

When you start a recording (`termrec run demo`) your prompt shows:

```
❯ [ON AIR] demo ~/projects/termrec
```

and disappears again the moment you `exit`.
