#!/bin/bash

# stop generateLore process
pkill -f generateLore.sh

# clear all basher files but keep directories
find /home/bashers -type f -delete

# remove empty folders inside basher homes except main dirs
find /home/bashers -mindepth 2 -type d -empty -delete

# wipe vault contents
rm -rf /opt/Bashrot_vault/*

# clear old ACLs
setfacl -b /opt/Bashrot_vault

# reset vault ACLs
setfacl -m g:guards:rwx /opt/Bashrot_vault
setfacl -m g:wardens:rwx /opt/Bashrot_vault
setfacl -m g:bashers:--x /opt/Bashrot_vault

# recreate hidden vulnerable directory
mkdir -p /opt/Bashrot_vault/.shadow_passage

setfacl -m g:bashers:--x /opt/Bashrot_vault/.shadow_passage
setfacl -m g:guards:rwx /opt/Bashrot_vault/.shadow_passage
setfacl -m g:wardens:rwx /opt/Bashrot_vault/.shadow_passage

echo "timeline wiped successfully"