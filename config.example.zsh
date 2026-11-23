# claude-cmux-tools configuration.
# Copy to ~/.config/claude-cmux-tools/config.zsh and edit. Both claude-router and the Raycast
# command source this file. It is plain zsh, so $HOME and quoting work as usual.

# --- claude-router -------------------------------------------------------------------------

# Accounts: name -> CLAUDE_CONFIG_DIR. An empty value means Claude Code's default (~/.claude).
# Log in once per account: CLAUDE_CONFIG_DIR=<dir> claude, then /login.
typeset -A CCT_ACCOUNTS=(
  personal ""
  work     "$HOME/.claude-work"
)

# Account used when no route matches.
CCT_DEFAULT_ACCOUNT=personal

# Routes, first match wins. Format: "<kind>:<pattern>|<account>"
#   workspace:<glob>  the cmux workspace title matches <glob> (case-insensitive)
#   path:<dir>        $PWD is <dir> or below it
#   remote:<glob>     the git "origin" URL of $PWD matches <glob>
# CLAUDE_ACCOUNT=<name> in the environment overrides every route.
CCT_ROUTES=(
  "workspace:*acme*|work"
  "path:$HOME/acme|work"
  "remote:*github.com?acme-inc/*|work"
)

# MCP servers added with the default account live in ~/.claude.json. If true, the router hands
# the user-scope and project-scope servers to the other accounts on every start.
CCT_SHARE_MCP=false

# API backends: Anthropic-compatible endpoints with an API key instead of a subscription login.
# Only `claude-router --backend <name>` uses one; routes never pick a backend.
# Format: name -> "<config dir>|<base url>|<key command>|<model>|<small model>"
#   config dir   own CLAUDE_CONFIG_DIR, so backend sessions do not mix with the accounts
#   base url     the API root; claude calls <base url>/v1/messages
#   key command  prints the API key, e.g. from the macOS Keychain. Never put the key itself here.
#   small model  used for background and Haiku-class calls; empty = same as model
# Store a key: security add-generic-password -s example-api-key -a "$USER" -w
typeset -A CCT_BACKENDS=(
  # example "$HOME/.claude-example|https://api.example.com|security find-generic-password -s example-api-key -w|model-large|model-small"
)

# Path of the real claude binary. Default: ~/.local/bin/claude (native installer).
# CCT_CLAUDE_BIN=$HOME/.local/bin/claude

# --- claude-handover -------------------------------------------------------------------------

# Command that --prefill puts on the tab's shell line. Default: claude. Use your alias if you have
# one, for example c.
# CCT_CLAUDE_CMD=claude

# --- claude-failover (StopFailure hook, see README) -----------------------------------------

# Accounts a rate-limited session may move to, as a ring in this order. When a session ends a
# turn on a usage limit, the hook continues it in a new cmux tab on the next account of this list
# that has usage left. Names come from CCT_ACCOUNTS; backends are not supported. Fewer than two
# names = failover off. Only list accounts that may see each other's work: the session's
# transcript moves with it.
CCT_FAILOVER_ACCOUNTS=()
# CCT_FAILOVER_ACCOUNTS=(personal work)

# Used only when the usage endpoint gives no answer and the limit message names no reset time:
# an account then counts as out of usage for this many hours after its limit.
CCT_FAILOVER_COOLDOWN_HOURS=5

# send    = the new tab starts the session at once
# prefill = the new tab shows the command; you press Enter to start it
CCT_FAILOVER_MODE=send

# true  = once the new tab is open, close the rate-limited tab. The new tab waits for the old
#         claude process to exit and continues the SAME session id.
# false = keep both tabs. The new tab continues a fork (new session id, same history).
CCT_FAILOVER_CLOSE_ORIGINAL=true

# First message of the session on the next account.
CCT_FAILOVER_PROMPT="The previous Claude account hit its usage limit, so this session continues on another account. Continue the task from where the last turn stopped."

# Message typed into the same tab when no account had usage left and the first one has reset.
# CCT_FAILOVER_WAKE_PROMPT="The Claude accounts were out of usage and have reset. Continue the task from where the last turn stopped."

# Tuning, defaults shown:
# CCT_FAILOVER_WAIT_SECONDS=30     new tab waits this long for the old process, then forks
# CCT_FAILOVER_REPEAT_MINUTES=10   a 2nd StopFailure of the same limit in this time does nothing
# CCT_FAILOVER_WAKE_SLACK=120      seconds after the reset before the wake prompt is typed
# CCT_USAGE_CACHE_SECONDS=120      how long an answer of the usage endpoint is reused
# CCT_USAGE_STALE_SECONDS=900      max age of a cached answer when the endpoint fails
# CCT_USAGE_TIMEOUT=8              curl timeout for the usage endpoint, in seconds

# --- Raycast "Claude from Context" ---------------------------------------------------------

# Where a Linear issue or GitHub PR opens.
# Format: "<kind>:<match>|<cwd>|<workspace title>|<github owner/repo>"
#   linear:<org>         https://linear.app/<org>/issue/KEY-123/... (and /review/... links)
#   github:<owner/repo>  https://github.com/<owner/repo>/pull/123
# The 4th field (Linear only) lets an issue find its PR through gh. The workspace title is compared
# without leading emoji and spaces, so "Acme" matches the workspace "🚀 Acme". Leave it empty to
# use the focused workspace.
CCT_CONTEXTS=(
  "linear:acme|$HOME/acme/monorepo|Acme|acme-inc/monorepo"
  "github:acme-inc/monorepo|$HOME/acme/monorepo|Acme"
)

# Everything without a URL (a screenshot of Outlook, Teams, Excel, ...) starts here.
CCT_NO_URL_CWD=$HOME/notes
# Workspace for those tabs; empty = the focused workspace.
CCT_NO_URL_WORKSPACE="Notes"
# Window-title globs that pick another workspace, first match wins. Format: "<glob>|<workspace>"
# Outlook's title holds the selected mailbox, e.g. "Inbox • you@acme.com".
CCT_NO_URL_ROUTES=(
  "*@acme.com*|Notes / Acme"
)

# Folder when nothing else gives one (no context, no usable cmux folder).
CCT_DEFAULT_CWD=$HOME
