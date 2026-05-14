#!/bin/bash

mkdir -p /opt/Bashrot_vault
setfacl -m g:guards:rwx /opt/Bashrot_vault
setfacl -m g:wardens:rwx /opt/Bashrot_vault
setfacl -m g:bashers:--x /opt/Bashrot_vault
mkdir -p /opt/Bashrot_vault/.shadow_passage
setfacl -m g:bashers:--x /opt/Bashrot_vault/.shadow_passage
setfacl -m g:guards:rwx /opt/Bashrot_vault/.shadow_passage
setfacl -m g:wardens:rwx /opt/Bashrot_vault/.shadow_passage