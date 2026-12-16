#!/bin/sh
# Closes the endpoint (every request gets a 404) after COMPUTER_GUEST_UNTIL
# (YYYY-MM-DD, UTC, the last day served), and at once without a usable token.
set -eu

closed=/tmp/computer-guest-closed
token="${COMPUTER_GUEST_TOKEN:-}"
until_date="${COMPUTER_GUEST_UNTIL:-}"

if [ "${#token}" -lt 20 ] || ! echo "$until_date" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
    touch "$closed"
    echo "computer-guest: closed, no usable token or end date"
    exit 0
fi

last_day=$(echo "$until_date" | tr -d -)
(
    while [ "$(date -u +%Y%m%d)" -le "$last_day" ]; do
        sleep 600
    done
    touch "$closed"
    echo "computer-guest: closed, $until_date has passed"
) &
