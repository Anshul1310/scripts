#!/bin/bash

active_user_group=$(id -g -n)

if [ "$active_user_group" != "wardens" ] && [ "$active_user_group" != "root" ]; then
    echo "Access Denied"
    exit 1
fi
heistlogfile="/log/heist.log"
leaderboardlogfile="/log/trendsetters.log"
historyfile="/log/trendsetters_history.txt"
sudo touch "$leaderboardlogfile"
sudo touch "$historyfile"
sudo setfacl -m g:guards:r "$leaderboardlogfile"
sudo setfacl -m g:wardens:rw "$leaderboardlogfile"
sudo setfacl -m g:bashers:--- "$leaderboardlogfile"

abhi_ka_timestamp=$(date +%s)
total_active_bashers=$(ls -1d /home/bashers/*/ 2>/dev/null | wc -l)

if [ "$total_active_bashers" -eq 0 ]; then
    total_active_bashers=1
fi

parseddatatemp="/tmp/parsed_heist_data.txt"
> "$parseddatatemp"

if [ -f "$heistlogfile" ]; then
    while IFS='|' read -r raw_time basher_name remainder; do
        clean_time=$(echo "$raw_time" | tr -d '[]' | xargs)
        epoch_time=$(date -d "$clean_time" +%s 2>/dev/null)
        clean_basher=$(echo "$basher_name" | xargs)

        if [ -n "$epoch_time" ]; then
            echo "$epoch_time | $clean_basher" >> "$parseddatatemp"
        fi
    done < "$heistlogfile"
fi
sorted_scores_temp="/tmp/calculated_scores.txt"
awk -v current_time="$abhi_ka_timestamp" -v total_bashers="$total_active_bashers" -F ' \\| ' '
{
    heist_time = $1
    basher_name = $2

    time_difference = current_time - heist_time

    if (time_difference <= 86400) {
        time_bucket = int(heist_time / 300)
        bucket_counts[basher_name, time_bucket] += 1

        if (heist_time > latest_heist_time[basher_name]) {
            latest_heist_time[basher_name] = heist_time
        }

        if (heist_time > global_latest_time) {
            global_latest_time = heist_time
            clutch_basher = basher_name
        }
    }
}
END {
    for (combo in bucket_counts) {
        split(combo, parts, SUBSEP)
        current_basher = parts[1]
        current_count = bucket_counts[combo]

        if (current_count > max_streak[current_basher]) {
            max_streak[current_basher] = current_count
        }
    }

    for (basher_name in latest_heist_time) {
        streak_score = max_streak[basher_name] * 50
        clutch_score = 0
        if (basher_name == clutch_basher) {
            clutch_score = 150
        }
        idle_time = current_time - latest_heist_time[basher_name]
        if (idle_time < 1) {
            idle_time = 1
        }
        decay_score = log(idle_time) * 10
        final_score = (streak_score + clutch_score - decay_score) / total_bashers
        print final_score, latest_heist_time[basher_name], basher_name
    }
}' "$parseddatatemp" | sort -k1,1nr -k2,2nr > "$sorted_scores_temp"
final_output_temp="/tmp/final_leaderboard.txt"
echo "LeaderBoard" > "$final_output_temp"
current_rank=1
while read -r score last_activity basher_name; do
    if [ "$current_rank" -le 3 ]; then
        previous_rank=$(grep -w "$basher_name" "$historyfile" | cut -d':' -f1)
        if [ -z "$previous_rank" ]; then
            movement_tag="[NEW]"
        elif [ "$current_rank" -lt "$previous_rank" ]; then
            positions_jumped=$((previous_rank - current_rank))
            movement_tag="[UP $positions_jumped]"
        elif [ "$current_rank" -gt "$previous_rank" ]; then
            positions_fallen=$((current_rank - previous_rank))
            movement_tag="[DOWN $positions_fallen]"
        else
            movement_tag="[SAME]"
        fi
        formatted_score=$(printf "%.2f" "$score")
        echo "$current_rank. $basher_name - Score: $formatted_score $movement_tag" >> "$final_output_temp"
        current_rank=$((current_rank + 1))
    fi
done < "$sorted_scores_temp"
cat "$final_output_temp" | sudo tee "$leaderboardlogfile" > /dev/null
cat "$final_output_temp"
new_history_temp="/tmp/new_history.txt"
> "$new_history_temp"
current_rank=1
while read -r score last_activity basher_name; do
    echo "$current_rank:$basher_name" >> "$new_history_temp"
    current_rank=$((current_rank + 1))
done < "$sorted_scores_temp"
sudo mv "$new_history_temp" "$historyfile"
rm -f "$parseddatatemp" "$sorted_scores_temp" "$final_output_temp"