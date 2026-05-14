#!/bin/bash

slang_file="/scripts/slang.txt"
vault_location="/opt/Bashrot_vault"

mkdir -p "$vault_location"

while true
do 
    censored_words=$(sed \
's/cringe/******/g' \
's/mid/***/g' \
"$slang_file")
    echo "$censored_words" > "$vault_location/censored_slang.txt"
    random_word=$(echo "$censored_words" | shuf -n 1)
    encoded_word=$(echo "$random_word" | base64)
    filename="vault_$(date +%s).txt"
    echo "$encoded_word" > "$vault_location/$filename"
    sleep 30
done

