#!/bin/bash

sudo apt-get update || true
sudo apt install -y jp2a || true
sudo apt install -y yq || true
sudo apt install -y curl || true
sudo apt install -y acl || true

if ! getent group wardens >/dev/null; then
    sudo groupadd wardens
fi

if ! getent group guards >/dev/null; then
    sudo groupadd guards
fi

if ! getent group bashers >/dev/null; then
    sudo groupadd bashers
fi

sudo mkdir -p /profile_photo
sudo chmod 777 /profile_photo

filename="roster.yaml"

count=$(yq -r '.roster.bashers | length' "$filename")

for ((i=0; i<count; i++))
do
    user=$(yq -r ".roster.bashers[$i].username" "$filename")
    public_key=$(yq -r ".roster.bashers[$i].public_key" "$filename")

    if id "$user" >/dev/null 2>&1; then
        echo "$user already exists"
    else
        echo "Creating basher user $user"

        sudo useradd -m -d "/home/bashers/$user" -g bashers "$user"
        sudo passwd -l "$user"

        sudo mkdir -p "/home/bashers/$user/Drop_Zone"

        echo "alias sus='ls'" | sudo tee -a "/home/bashers/$user/.bashrc" >/dev/null
        echo "alias cap='clear'" | sudo tee -a "/home/bashers/$user/.bashrc" >/dev/null
        echo "alias mog='tail'" | sudo tee -a "/home/bashers/$user/.bashrc" >/dev/null
    fi

    sudo mkdir -p "/home/bashers/$user/.ssh"
    echo "$public_key" | sudo tee "/home/bashers/$user/.ssh/authorized_keys" >/dev/null

    sudo chmod 700 "/home/bashers/$user"
    sudo chmod 700 "/home/bashers/$user/.ssh"
    sudo chmod 600 "/home/bashers/$user/.ssh/authorized_keys"

    sudo chown -R "$user:bashers" "/home/bashers/$user"

    sudo setfacl -m g:guards:rwx "/home/bashers/$user"
    sudo setfacl -m g:wardens:rwx "/home/bashers/$user"

    avatar_url=$(yq -r ".roster.bashers[$i].image_url" "$filename")

    if curl -L "$avatar_url" -o "/profile_photo/${user}.jpg"; then
        jp2a "/profile_photo/${user}.jpg" > "/profile_photo/${user}.txt"
        sudo mv "/profile_photo/${user}.txt" "/home/bashers/$user/.avatar.txt"
        sudo chown "$user:bashers" "/home/bashers/$user/.avatar.txt"
    fi

    grep -qxF 'cat ~/.avatar.txt' "/home/bashers/$user/.bashrc" || \
    echo 'cat ~/.avatar.txt' | sudo tee -a "/home/bashers/$user/.bashrc" >/dev/null

done

count=$(yq -r '.roster.guards | length' "$filename")

for ((i=0; i<count; i++))
do
    guards=$(yq -r ".roster.guards[$i].username" "$filename")
    public_key=$(yq -r ".roster.guards[$i].public_key" "$filename")

    if id "$guards" >/dev/null 2>&1; then
        echo "$guards already exists"
    else
        echo "Creating guard user $guards"

        sudo useradd -m -d "/home/guards/$guards" -g guards "$guards"
        sudo passwd -l "$guards"
    fi

    sudo mkdir -p "/home/guards/$guards/Drop_Zone"
    sudo mkdir -p "/home/guards/$guards/.ssh"

    echo "$public_key" | sudo tee "/home/guards/$guards/.ssh/authorized_keys" >/dev/null

    sudo chmod 700 "/home/guards/$guards/.ssh"
    sudo chmod 600 "/home/guards/$guards/.ssh/authorized_keys"

    sudo chown -R "$guards:guards" "/home/guards/$guards"

    sudo setfacl -m g:wardens:rwx "/home/guards/$guards"

    avatar_url=$(yq -r ".roster.guards[$i].image_url" "$filename")

    if curl -L "$avatar_url" -o "/profile_photo/${guards}.jpg"; then
        jp2a "/profile_photo/${guards}.jpg" > "/profile_photo/${guards}.txt"
        sudo mv "/profile_photo/${guards}.txt" "/home/guards/$guards/.avatar.txt"
        sudo chown "$guards:guards" "/home/guards/$guards/.avatar.txt"
    fi

    grep -qxF 'cat ~/.avatar.txt' "/home/guards/$guards/.bashrc" || \
    echo 'cat ~/.avatar.txt' | sudo tee -a "/home/guards/$guards/.bashrc" >/dev/null
done

count=$(yq -r '.roster.wardens | length' "$filename")

for ((i=0; i<count; i++))
do
    warden=$(yq -r ".roster.wardens[$i].username" "$filename")
    public_key=$(yq -r ".roster.wardens[$i].public_key" "$filename")

    if id "$warden" >/dev/null 2>&1; then
        echo "$warden already exists"
    else
        echo "Creating warden user $warden"

        sudo useradd -m -d "/home/wardens/$warden" -g wardens "$warden"
        sudo passwd -l "$warden"
    fi

    sudo mkdir -p "/home/wardens/$warden/.ssh"

    echo "$public_key" | sudo tee "/home/wardens/$warden/.ssh/authorized_keys" >/dev/null

    sudo chmod 700 "/home/wardens/$warden"
    sudo chmod 700 "/home/wardens/$warden/.ssh"
    sudo chmod 600 "/home/wardens/$warden/.ssh/authorized_keys"

    sudo chown -R "$warden:wardens" "/home/wardens/$warden"

    avatar_url=$(yq -r ".roster.wardens[$i].image_url" "$filename")

    if curl -L "$avatar_url" -o "/profile_photo/${warden}.jpg"; then
        jp2a "/profile_photo/${warden}.jpg" > "/profile_photo/${warden}.txt"
        sudo mv "/profile_photo/${warden}.txt" "/home/wardens/$warden/.avatar.txt"
        sudo chown "$warden:wardens" "/home/wardens/$warden/.avatar.txt"
    fi

    grep -qxF 'cat ~/.avatar.txt' "/home/wardens/$warden/.bashrc" || \
    echo 'cat ~/.avatar.txt' | sudo tee -a "/home/wardens/$warden/.bashrc" >/dev/null
done

for basher_dir in /home/bashers/*
do
    if [ -d "$basher_dir" ]; then
        existing_user=$(basename "$basher_dir")
        is_in_yaml=$(yq -r ".roster.bashers[] | select(.username == \"$existing_user\") | .username" "$filename")
        if [ -z "$is_in_yaml" ]; then
            echo "Revoking access for $existing_user"
            sudo rm -f "$basher_dir/.ssh/authorized_keys"
            sudo touch "$basher_dir/.ssh/authorized_keys"
            sudo chmod 600 "$basher_dir/.ssh/authorized_keys"
        fi
    fi
done

echo "done"