#!/bin/sh
# Wait (bounded) for the KDE Wayland compatibility bridge to register its
# Mutter D-Bus names before the root uuyc server starts.
#
# uuyc.socket can activate uuyc.service before the logged-in user's bridge has
# claimed org.gnome.Mutter.DisplayConfig.  A short head start avoids the first
# remote session failing with no display information.  This script never
# blocks boot indefinitely.
candidates=""
for bus in /run/user/[0-9]*/bus; do
    [ -S "$bus" ] || continue
    owner=$(stat -c %U "$bus" 2>/dev/null) || continue
    [ -n "$owner" ] && [ "$owner" != root ] || continue
    candidates="$candidates $bus"
done
[ -n "$candidates" ] || exit 0

i=0
while [ "$i" -lt 150 ]; do
    for bus in $candidates; do
        owner=$(stat -c %U "$bus" 2>/dev/null) || continue
        if runuser -u "$owner" -- env -u LD_PRELOAD DBUS_SESSION_BUS_ADDRESS="unix:path=$bus" \
            timeout 1 gdbus call --session \
                --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus \
                --method org.freedesktop.DBus.NameHasOwner \
                org.gnome.Mutter.DisplayConfig 2>/dev/null | grep -q '(true,)'; then
            exit 0
        fi
    done
    i=$((i + 1))
    sleep 0.1
done
exit 0
