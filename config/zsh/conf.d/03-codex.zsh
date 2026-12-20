# Codex CLI config directory.
#
# CODEX_HOME is the single base dir the Codex CLI reads (default ~/.codex).
# config.toml, auth.json (login) and sessions live under it, so each
# CODEX_HOME has its own login (with the default file-based credential store).
#
# Same expression as 02-claude.zsh: honor an existing value, otherwise
# default to the XDG path next to claude/gemini under ~/.config.
export CODEX_HOME="${CODEX_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/codex}"

# Unlike Claude Code, Codex does not create the directory: it exits with
# "CODEX_HOME points to ..., but that path does not exist" (codex-cli
# 0.179.0). Create it here, where the variable is decided, so a `git pull`
# works without re-running install.sh. 700 because it holds auth.json and
# session history; an existing directory's mode is left alone.
[[ -d "$CODEX_HOME" ]] || mkdir -p -m 700 "$CODEX_HOME"
