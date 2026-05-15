#!/bin/bash

slang_file="/scripts/slang.txt"
vault_location="/opt/Bashrot_vault"

mkdir -p "$vault_location"

while true
do 
    censored_words=$(sed \
    -e 's/fuck/****/g' \
    -e 's/heck/****/g' \
    -e 's/stupid/******/g' \
    "$slang_file")
    echo "$censored_words" > "$vault_location/censored_slang.txt"
    random_word=$(echo "$censored_words" | shuf -n 1)
    encoded_word=$(echo -n "$random_word" | base64)
    nameoffile="vault_$(date +%s).txt"
    echo "$encoded_word" > "$vault_location/$nameoffile"
    sleep 30
done

