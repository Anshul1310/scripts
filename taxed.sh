#!/bin/bash

log_destination="/var/log/tax.log"

awk -F ' \\| ' '
{
    basher_totals[$2] += $3
}
END {
    for (basher_name in basher_totals) {
        print basher_totals[basher_name] " KB", basher_name
    }
}' "$log_destination" | sort -nr

#*/5 * * * 5,6 /scripts/collectTax.sh , use this to run a cronjob