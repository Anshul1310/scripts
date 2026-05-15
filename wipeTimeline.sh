#!/bin/bash

pkill -f generateLore.sh
find /home/bashers -type f -delete
find /home/bashers -mindepth 2 -type d -empty -delete
rm -rf /opt/Bashrot_vault/*
setfacl -b /opt/Bashrot_vault
setfacl -m g:guards:rwx /opt/Bashrot_vault
setfacl -m g:wardens:rwx /opt/Bashrot_vault
setfacl -m g:bashers:--x /opt/Bashrot_vault
mkdir -p /opt/Bashrot_vault/.shadow_passage
setfacl -m g:bashers:--x /opt/Bashrot_vault/.shadow_passage
setfacl -m g:guards:rwx /opt/Bashrot_vault/.shadow_passage
setfacl -m g:wardens:rwx /opt/Bashrot_vault/.shadow_passage
echo "timeline wiped successfully"