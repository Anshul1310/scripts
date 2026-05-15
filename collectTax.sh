#!/bin/bash

apna_log_path="/apne_logs/tax.log"
sudo mkdir -p /apne_logs
sudo touch "$apna_log_path"
sudo setfacl -m g:guards:r "$apna_log_path"
sudo setfacl -m g:wardens:r "$apna_log_path"
sudo setfacl -m g:bashers:--- "$apna_log_path"

for basher_directory in /home/bashers/*
do
    if [ -d "$basher_directory" ]; then
        mbsizedir=$(sudo du -sm "$basher_directory" | cut -f1)
        
        if [ "$mbsizedir" -gt 5 ]
        then
            basher_name=$(basename "$basher_directory")
            oldest_files=$(sudo find "$basher_directory" -type f -exec ls -tr {} + | head -n 3)
            for single_file in $oldest_files
            do
                file_size_kb=$(sudo du -k "$single_file" | cut -f1)
                actual_file_name=$(basename "$single_file")
                current_timestamp=$(date "+%Y-%m-%d %H:%M:%S")
                echo "[$current_timestamp] | $basher_name | $file_size_kb | $actual_file_name" | sudo tee -a "$apna_log_path" > /dev/null
                sudo rm -f "$single_file"
            done
        fi
    fi
done