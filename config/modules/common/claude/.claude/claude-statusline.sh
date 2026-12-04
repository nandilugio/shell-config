#!/usr/bin/env bash

# Pure-inspired status line for Claude Code
# Minimalist design matching the Pure zsh theme
#
# Install (new machine):
#   Linked by the dotfiles' install script (module common/claude).
#   Add to ~/.claude/settings.json:
#     "statusLine": {
#       "type": "command",
#       "command": "~/.claude/claude-statusline.sh",
#       "hideVimModeIndicator": true,
#       "refreshInterval": 60
#     }
# Requires: bash 3.2+, jq >= 1.5, git >= 2.15; tmux when run inside it
# Portable: must run on macOS (BSD tools) and Linux (GNU tools) alike.

# No globbing anywhere; keeps unquoted expansions (path splitting) literal.
set -f

# The whole line (vim prefix included) is kept within max_width visible chars
# by walking the reduction ladder near the bottom. Inside tmux it follows the
# pane, less the 4 columns Claude Code pads the line with (observed, not
# documented: a 97-column pane showed at most 93).
max_width=${CLAUDE_MAX_STATUSLINE_WIDTH:-}
if [ -z "$max_width" ] && [ -n "${TMUX_PANE:-}" ]; then
    pane_width=$(tmux display -p -t "$TMUX_PANE" '#{pane_width}' 2>/dev/null)
    case "$pane_width" in
        ''|*[!0-9]*) ;;
        *) max_width=$(( pane_width - 4 )) ;;
    esac
fi
max_width=${max_width:-90}

# Theme colors: the terminal's palette.
DARK_GRAY=$'\033[90m'
CYAN=$'\033[36m'
YELLOW=$'\033[33m'

# Pure's git colors (prompt_pure_colors_default): its two 256-color values
# fixed, its named ones from the theme, as Pure does.
PURE_GIT_BRANCH=$'\033[38;5;242m'
PURE_GIT_DIRTY=$'\033[38;5;218m'
PURE_GIT_ACTION=$YELLOW
PURE_GIT_ARROW=$CYAN

# Heat of values (percentages, effort), cool to hot. Fixed, so the gradient
# doesn't depend on the theme; picked close to Tango Dark's yellow and red.
HEAT_GRAY=$'\033[38;5;242m'
HEAT_YELLOW=$'\033[38;5;178m'
HEAT_ORANGE=$'\033[38;5;208m'
HEAT_RED=$'\033[38;5;160m'

BOLD=$'\033[1m'
RESET=$'\033[0m'

# Single jq call: extract all needed fields at once, one per line.
# (Not @tsv: it backslash-escapes embedded tabs/newlines instead of raw output.)
# jq also reads the clock, sparing a `date` process: for each limit, the
# seconds left until its reset (negative once past) and the reset epoch (Unix
# seconds), both whole and empty without a numeric resets_at. Formatting stays
# with `date`: jq's local-time functions are 1.6+ and unstable by its manual.
{
    IFS= read -r cwd
    IFS= read -r model
    IFS= read -r effort
    IFS= read -r context_used
    IFS= read -r five_hour
    IFS= read -r five_hour_left
    IFS= read -r five_hour_reset
    IFS= read -r seven_day
    IFS= read -r seven_day_left
    IFS= read -r seven_day_reset
    IFS= read -r vim_mode
} <<<"$(
    jq -r '
        def secs_left: if type == "number" then . - now | floor else "" end;
        def epoch: if type == "number" then floor else "" end;
        (.workspace.current_dir // .cwd),
        (.model.display_name // "Claude"),
        (.effort.level // ""),
        (.context_window.used_percentage // ""),
        (.rate_limits.five_hour.used_percentage // ""),
        (.rate_limits.five_hour.resets_at | secs_left),
        (.rate_limits.five_hour.resets_at | epoch),
        (.rate_limits.seven_day.used_percentage // ""),
        (.rate_limits.seven_day.resets_at | secs_left),
        (.rate_limits.seven_day.resets_at | epoch),
        (.vim.mode // "")
    '
)"

# Helpers return a single value in REPLY (sparing the subshell of a $(...)
# capture), and several in named globals.

# $HOME prefix collapsed to ~ (e.g. /Users/nandosq/dev -> ~/dev).
collapse_home() {
    local path="$1" home="${HOME:-}"
    if [ -n "$home" ]; then
        if [ "$path" = "$home" ]; then
            path="~"
        elif [ "${path#"$home"/}" != "$path" ]; then
            path="~/${path#"$home"/}"
        fi
    fi
    REPLY="$path"
}

# Fish-style abbreviation: every ancestor element shortened to its first
# $2 characters, last element kept in full (e.g. ~/dev/foo/bar -> ~/de/fo/bar).
# As in fish, a leading dot doesn't count (.claude -> .c at width 1).
abbreviate_path() {
    local path="$1" width="$2"

    local last="${path##*/}"
    local dir="${path%/*}"

    if [ "$dir" = "$path" ] || [ -z "$dir" ]; then
        REPLY="$path"
        return
    fi

    local abbreviated=""
    local IFS='/'
    local part
    for part in $dir; do
        if [ -z "$part" ]; then
            abbreviated="$abbreviated/"
        else
            case "$part" in
                .*) abbreviated="$abbreviated${part:0:width+1}/" ;;
                *)  abbreviated="$abbreviated${part:0:width}/" ;;
            esac
        fi
    done

    REPLY="${abbreviated}${last}"
}

# Single git call: `status --porcelain=v2 --branch` reports branch/detached
# state, ahead/behind counts, and dirty status all in one subprocess.
# Sets GIT_TEXT/GIT_LEN (full branch) and GIT_TEXT_SHORT/GIT_LEN_SHORT
# (branch as first8…last8; same as full when the branch is 17 chars or less).
# All empty/0 when not in a git repository.
read_git_segment() {
    local cwd="$1"
    GIT_TEXT="" GIT_LEN=0 GIT_TEXT_SHORT="" GIT_LEN_SHORT=0

    local status
    status=$(git -C "$cwd" --no-optional-locks status --porcelain=v2 --branch 2>/dev/null) || return
    [ -n "$status" ] || return

    local branch="" ahead=0 behind=0 dirty=""
    while IFS= read -r line; do
        case "$line" in
            "# branch.head "*)
                branch="${line#"# branch.head "}"
                [ "$branch" = "(detached)" ] && branch="HEAD"
                ;;
            "# branch.ab "*)
                # format: # branch.ab +<ahead> -<behind>
                local ab="${line#"# branch.ab "}"
                ahead="${ab#+}"; ahead="${ahead%% *}"
                behind="${ab##* -}"
                ;;
            "#"*) ;;
            *) dirty="*" ;;
        esac
    done <<<"$status"

    [ -n "$branch" ] || return

    local arrows=""
    [ "$ahead" -gt 0 ] 2>/dev/null && arrows="${arrows}⇡"
    [ "$behind" -gt 0 ] 2>/dev/null && arrows="${arrows}⇣"

    local gitdir
    gitdir=$(git -C "$cwd" --no-optional-locks rev-parse --absolute-git-dir 2>/dev/null)
    local action=""
    if [ -n "$gitdir" ]; then
        if [ -d "$gitdir/rebase-merge" ]; then
            action="rebase"
        elif [ -f "$gitdir/rebase-apply/applying" ]; then
            action="am"
        elif [ -d "$gitdir/rebase-apply" ]; then
            action="rebase"
        elif [ -f "$gitdir/MERGE_HEAD" ]; then
            action="merge"
        elif [ -f "$gitdir/CHERRY_PICK_HEAD" ]; then
            action="cherry-pick"
        elif [ -f "$gitdir/REVERT_HEAD" ]; then
            action="revert"
        elif [ -f "$gitdir/BISECT_LOG" ]; then
            action="bisect"
        fi
    fi

    local suffix="" suffix_len=0
    [ -n "$dirty" ] && { suffix+="${PURE_GIT_DIRTY}${dirty}${RESET}"; suffix_len=$((suffix_len + 1)); }
    [ -n "$action" ] && { suffix+="${PURE_GIT_ACTION} ${action}${RESET}"; suffix_len=$((suffix_len + 1 + ${#action})); }
    [ -n "$arrows" ] && { suffix+="${PURE_GIT_ARROW} ${arrows}${RESET}"; suffix_len=$((suffix_len + 1 + ${#arrows})); }

    GIT_TEXT="${PURE_GIT_BRANCH}${branch}${RESET}${suffix}"
    GIT_LEN=$(( ${#branch} + suffix_len ))
    if [ "${#branch}" -gt 17 ]; then
        GIT_TEXT_SHORT="${PURE_GIT_BRANCH}${branch:0:8}${DARK_GRAY}…${PURE_GIT_BRANCH}${branch: -8}${RESET}${suffix}"
        GIT_LEN_SHORT=$(( 17 + suffix_len ))
    else
        GIT_TEXT_SHORT="$GIT_TEXT"
        GIT_LEN_SHORT=$GIT_LEN
    fi
}

# Format an epoch (Unix seconds) with a strftime string, trying BSD (-r) then
# GNU (-d @) date. Empty on any failure (non-numeric epoch, no date binary).
fmt_epoch() {
    local epoch="$1" fmt="$2"
    REPLY=""
    case "$epoch" in
        ''|*[!0-9]*) return ;;
    esac
    REPLY=$(date -r "$epoch" +"$fmt" 2>/dev/null || date -d "@$epoch" +"$fmt" 2>/dev/null)
}

# Usage color gradient: gray (low) -> yellow -> orange -> red (near full).
usage_color() {
    local used="$1"
    if [ "$used" -lt 50 ]; then
        REPLY="$HEAT_GRAY"
    elif [ "$used" -lt 70 ]; then
        REPLY="$HEAT_YELLOW"
    elif [ "$used" -lt 90 ]; then
        REPLY="$HEAT_ORANGE"
    else
        REPLY="$HEAT_RED"
    fi
}

# Effort color: gray below high, yellow at high, orange at xhigh, red at max.
effort_color() {
    case "$1" in
        high)  REPLY="$HEAT_YELLOW" ;;
        xhigh) REPLY="$HEAT_ORANGE" ;;
        max)   REPLY="$HEAT_RED" ;;
        *)     REPLY="$HEAT_GRAY" ;;
    esac
}

# Compact model name: first two chars of the name plus the first
# version-looking token (contains a digit), parenthetical suffix dropped
# (e.g. "Opus 4.8 (1M context)" -> "Op4.8", "Fable 5" -> "Fa5").
abbrev_model() {
    local name="${1%% (*}" rest tok
    REPLY="${name:0:2}"
    rest="${name#* }"
    [ "$rest" = "$name" ] && return
    for tok in $rest; do
        case "$tok" in
            *[0-9]*) REPLY="${REPLY}${tok}"; return ;;
        esac
    done
}

# Segments as parallel arrays: colored text, visible length, active flag.
seg_texts=()
seg_lens=()
seg_on=()

add_seg() { # <visible_len> <colored_text>; leaves the new index in LAST_IDX
    seg_lens+=("$1")
    seg_texts+=("$2")
    seg_on+=(1)
    LAST_IDX=$(( ${#seg_texts[@]} - 1 ))
}

# Whether <pct> exceeds the share of its window elapsed by now, the window
# being the <period> seconds ending <secs_left> from now. Never when the reset
# is past (negative), unknown (empty) or further than a whole window away.
ahead_of_pace() {
    local pct="$1" secs_left="$2" period="$3"
    case "$secs_left" in
        ''|*[!0-9]*) return 1 ;;
    esac
    [ "$secs_left" -le "$period" ] || return 1
    [ $(( pct * period )) -gt $(( 100 * (period - secs_left) )) ]
}

# Colored "<prefix><pct>%" usage segment, skipped (LAST_IDX=-1) if not numeric.
# Truncates any fractional part (values arrive as integers in practice).
# A colored (highlighted) one gets, from the optional window details, the
# reset as "(<reset>)" after it and a red "*" in front when ahead of pace.
add_usage_seg() { # <prefix> <value> [<secs_left> <period> <reset_epoch> <reset_fmt>]
    local prefix="$1" value="$2" secs_left="${3:-}" period="${4:-}"
    local reset_epoch="${5:-}" reset_fmt="${6:-}"
    LAST_IDX=-1
    local pct="${value%%[.,]*}"
    case "$pct" in
        ''|*[!0-9]*) return ;;
    esac
    usage_color "$pct"
    local color="$REPLY" text="${prefix}${pct}%" mark=""
    if [ "$color" != "$HEAT_GRAY" ]; then
        ahead_of_pace "$pct" "$secs_left" "$period" && mark="*"
        fmt_epoch "$reset_epoch" "$reset_fmt"
        [ -n "$REPLY" ] && text+="(${REPLY})"
    fi
    add_seg $(( ${#mark} + ${#text} )) "${mark:+${HEAT_RED}${mark}}${color}${text}${RESET}"
}

drop_seg() { # deactivate segment by index (-1 = absent) and its separator
    local i="$1"
    { [ "$i" -ge 0 ] && [ "${seg_on[$i]}" = 1 ]; } || return
    seg_on[$i]=0
    total=$(( total - seg_lens[i] - 1 ))
}

swap_path() { # re-abbreviate the path segment (always index 0) to width $1
    abbreviate_path "$path_display" "$1"
    total=$(( total - seg_lens[0] + ${#REPLY} ))
    seg_lens[0]=${#REPLY}
    seg_texts[0]="${CYAN}${REPLY}${RESET}"
}

collapse_home "$cwd"
path_display=$REPLY
add_seg "${#path_display}" "${CYAN}${path_display}${RESET}"

read_git_segment "$cwd"
idx_git=-1
if [ -n "$GIT_TEXT" ]; then
    add_seg "$GIT_LEN" "$GIT_TEXT"
    idx_git=$LAST_IDX
fi

# Fable stands out in orange; other models stay in the theme's cyan.
case "$model" in
    Fable*) model_color="$HEAT_ORANGE" ;;
    *)      model_color="$CYAN" ;;
esac
add_seg "${#model}" "${model_color}${model}${RESET}"
idx_model=$LAST_IDX

# Effort always truncated to 2 chars (lo/me/hi/xh/ma); the color carries it.
idx_effort=-1
if [ -n "$effort" ]; then
    effort_short="${effort:0:2}"
    effort_color "$effort"
    add_seg "${#effort_short}" "${REPLY}${effort_short}${RESET}"
    idx_effort=$LAST_IDX
fi

# Usage (c = context, h = 5-hour limit, w = 7-day limit). Null/absent until
# the first API response, and h/w only for subscribers — skipped then.
add_usage_seg "c" "$context_used"
add_usage_seg "h" "$five_hour" "$five_hour_left" $(( 5 * 3600 )) "$five_hour_reset" "%H:%M"
add_usage_seg "w" "$seven_day" "$seven_day_left" $(( 7 * 86400 )) "$seven_day_reset" "%a"

# Visible width: vim prefix and its space + brackets + segments + one pipe
# between each pair.
total=$(( 2 + ${#seg_texts[@]} - 1 ))
[ -n "$vim_mode" ] && total=$(( total + ${#vim_mode} + 2 ))
for len in "${seg_lens[@]}"; do
    total=$(( total + len ))
done

# Reduction ladder, applied in order until the line fits max_width:
# path fish-2 -> fish-1 -> short model -> short branch -> drop effort ->
# model. Path, branch and the percentages always stay: overflow is accepted
# if the line still doesn't fit.
step=0
while [ "$total" -gt "$max_width" ]; do
    case "$step" in
        0) swap_path 2 ;;
        1) swap_path 1 ;;
        2)
            abbrev_model "$model"
            if [ "${#REPLY}" -lt "${seg_lens[idx_model]}" ]; then
                total=$(( total - seg_lens[idx_model] + ${#REPLY} ))
                seg_lens[$idx_model]=${#REPLY}
                seg_texts[$idx_model]="${model_color}${REPLY}${RESET}"
            fi
            ;;
        3)
            if [ "$idx_git" -ge 0 ] && [ "$GIT_LEN_SHORT" -lt "$GIT_LEN" ]; then
                total=$(( total - seg_lens[idx_git] + GIT_LEN_SHORT ))
                seg_lens[$idx_git]=$GIT_LEN_SHORT
                seg_texts[$idx_git]="$GIT_TEXT_SHORT"
            fi
            ;;
        4) drop_seg "$idx_effort" ;;
        5) drop_seg "$idx_model" ;;
        *) break ;;
    esac
    step=$(( step + 1 ))
done

sep="${DARK_GRAY}|${RESET}"
line=""
for i in "${!seg_texts[@]}"; do
    [ "${seg_on[$i]}" = 1 ] || continue
    if [ -z "$line" ]; then
        line="${seg_texts[$i]}"
    else
        line+="${sep}${seg_texts[$i]}"
    fi
done

bracketed="${DARK_GRAY}[${RESET}${line}${DARK_GRAY}]${RESET}"

# Payload sends the mode already uppercase ("INSERT", "NORMAL", ...).
if [ -n "$vim_mode" ]; then
    printf "%s%s%s  %s" "$BOLD$DARK_GRAY" "$vim_mode" "$RESET" "$bracketed"
else
    printf "%s" "$bracketed"
fi
