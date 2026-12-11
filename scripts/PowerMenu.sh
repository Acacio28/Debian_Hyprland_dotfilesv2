#!/usr/bin/env bash
# /* ---- 💫 https://github.com/Acacio28 💫 ---- */
# Rofi power menu (icon grid). Replaces wlogout for the power actions.
# Theme comes from ~/.config/rofi/config.rasi -> KooL_style-7.rasi, so it
# automatically matches the launcher / wallust palette. The overrides below
# only reshape the window into a compact 3x2 grid.

# Toggle: a second press closes it instead of stacking a new instance
if pgrep -x rofi >/dev/null 2>&1; then
    pkill -x rofi
    exit 0
fi
SHUTDOWN="󰐥 Shutdown"
LOCK="󰌾 Lock"
LOGOUT="󰍃 Logout"
SUSPEND="󰒲 Suspend"
HIBERNATE="󰋣 Hibernate"
REBOOT="󰜉 Reboot"

# Compact uptime: "3 hours, 5 minutes" -> "3h 5m"
uptime_short() {
    uptime -p | sed 's/^up //' | awk '
        {
            out = ""
            for (i = 1; i <= NF; i++) {
                if ($i ~ /^[0-9,]+$/) { n = $i; continue }
                gsub(/,/, "", $i)
                if      ($i ~ /^second/) u = "s"
                else if ($i ~ /^minute/) u = "m"
                else if ($i ~ /^hour/)   u = "h"
                else if ($i ~ /^day/)    u = "d"
                else if ($i ~ /^week/)   u = "w"
                else if ($i ~ /^month/)  u = "M"
                else                      continue
                out = out (out == "" ? "" : " ") n u
            }
            print out
        }'
}

# The theme hides inputbar, so prompt never renders -- this row IS the title.
mesg="⏻ Power Menu  ·  up $(uptime_short)"

# ---------- main grid ----------
rofi_cmd() {
    rofi -dmenu \
        -mesg "$mesg" \
        -hover-select true \
        -theme-str 'window { width: 520px; }' \
        -theme-str 'mainbox { margin: 30px; children: [ "message", "listview" ]; }' \
        -theme-str 'listview { columns: 3; lines: 2; fixed-height: false; spacing: 12px; }' \
        -theme-str 'textbox { background-color: @background; text-color: @foreground; font: "JetBrainsMono Nerd Font SemiBold 13"; }' \
        -theme-str 'element { padding: 22px 6px; border-radius: 16px; background-color: @background; }' \
        -theme-str 'element normal.normal { background-color: @background; }' \
        -theme-str 'element-text { horizontal-align: 0.5; font: "JetBrainsMono Nerd Font SemiBold 14"; }' \
        -theme-str 'element-text selected, element selected.normal { border-radius: 16px; background-color: @color11; text-color: @foreground; }'
}

run_rofi() {
    printf '%s\n%s\n%s\n%s\n%s\n%s\n' \
        "$SHUTDOWN" "$LOGOUT" "$SUSPEND" "$HIBERNATE" "$REBOOT" "$LOCK" | rofi_cmd
}

# ---------- confirmation ----------
confirm_cmd() {
    local action="$1"
    rofi -dmenu \
        -mesg "Tebes hakarak hamate/${action}?" \
        -selected-row 1 \
        -theme-str 'window { width: 380px; }' \
        -theme-str 'mainbox { margin: 30px; children: [ "message", "listview" ]; }' \
        -theme-str 'listview { columns: 2; lines: 1; fixed-height: false; spacing: 12px; }' \
        -theme-str 'textbox { background-color: @background; text-color: @foreground; font: "JetBrainsMono Nerd Font SemiBold 13"; }' \
        -theme-str 'element { padding: 14px 6px; border-radius: 16px; background-color: @background; }' \
        -theme-str 'element normal.normal { background-color: @background; }' \
        -theme-str 'element-text { horizontal-align: 0.5; font: "JetBrainsMono Nerd Font SemiBold 14"; }' \
        -theme-str 'element-text selected, element selected.normal { border-radius: 16px; background-color: @color11; text-color: @foreground; }'
}

confirm_run() {
    local action="$1" cmd="$2"
    if [[ "$(printf 'Hakarak\nLakohi\n' | confirm_cmd "$action")" == "Hakarak" ]]; then
        eval "$cmd"
    fi
}

# ---------- dispatch ----------
chosen="$(run_rofi)"
case "$chosen" in
    "$LOCK")
        "$HOME/.config/hypr/scripts/LockScreen.sh"
        ;;
    "$LOGOUT")
        confirm_run "log out" "hyprctl dispatch exit 0"
        ;;
    "$SUSPEND")
        confirm_run "suspend this computer" "systemctl suspend"
        ;;
    "$HIBERNATE")
        confirm_run "hibernate" "systemctl hibernate"
        ;;
    "$REBOOT")
        confirm_run "reboot" "systemctl reboot"
        ;;
    "$SHUTDOWN")
        confirm_run "shut down" "systemctl poweroff"
        ;;
    *)
        exit 0
        ;;
esac
