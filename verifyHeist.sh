#!/bin/bash

sudo apt-get install inotify-tools -y || true

slang_dictionary="/scripts/slang.txt"
heistlogdestination="/log/heist.log"

sudo touch "$heistlogdestination"
sudo setfacl -m g:wardens:rw "$heistlogdestination"
sudo setfacl -m g:guards:r "$heistlogdestination"
sudo setfacl -m g:bashers:--- "$heistlogdestination"

inotifywait -m /home/bashers/*/Drop_Zone -e create |
while read monitored_directory event_type dropped_file
do
    full_file_path="$monitored_directory$dropped_file"
    sleep 1
    if [ ! -f "$full_file_path" ]
    then
        continue
    fi
    contentIndside=$(cat "$full_file_path" | tr -d '\n')
    if grep -qix "$contentIndside" "$slang_dictionary"
    then
        basher_identity=$(echo "$monitored_directory" | cut -d'/' -f4)
        timestampnow=$(date "+%Y-%m-%d %H:%M:%S")
        wall "ALERT: Basher $basher_identity has successfully bypassed the vault and stolen the Bashrot!"
        echo "[$timestampnow] | $basher_identity | SUCCESS | $dropped_file | $contentIndside" | sudo tee -a "$heistlogdestination" > /dev/null
        sudo rm -f "$full_file_path"
    fi
done