#!/bin/bash

for dir in /home/bashers/*
do
    size=$(du -sm "$dir" | cut -f1)

    if [ "$size" -gt 5 ]
    then
        basher=$(basename "$dir")
        for file in $(find "$dir" -type f | xargs ls -tr | head -n 3)
        do
            size_kb=$(du -k "$file" | cut -f1)
            timestamp=$(date "+%Y-%m-%d %H:%M:%S")
            echo "[$timestamp] | $basher | $size_kb | $file" >> /var/log/aura_tax.log
            rm "$file"
        done
    fi
done