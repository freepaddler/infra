#!/bin/sh
#
# Idempotent POSIX shell script to create users and groups (Linux, BusyBox, FreeBSD)
#

set -e

# Configuration (customize; avoid naming collisions)

USER_NAME="vagrant"
USER_ID=1001
USER_PASS="vagrant"
USER_SSH_PUB_KEY="ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEA6NF8iallvQVp22WDkTkyrtvp9eWW6A8YVr+kz4TjGYe7gHzIw+niNltGEFHzD8+v1I2YJ6oXevct1YeS0o9HZyN1Q9qgCgzUFtdOKLv6IedplqoPkcmF0aYet2PkEDo3MlTBckFXPITAMzF8dJSIFo9D8HfdOV0IAdx4O7PtixWKn5y2hMNG0zQPyUecp4pzC6kivAIhyfHilFR61RGL+GPXQ2MWZWFYbAGjyiYJnAmCP3NOTd0jMZEnDkbUvxhMmBYSdETk1rRgm+R4LOzFUGaHqHDLKLX+FIPKcF96hrucXzcWyLbIbEgE98OHlnVYCzRdK8jlqm8tehUc9c9WhQ== insecure_vagrant"
USER_HOME=
USER_GROUPS=
USER_GECOS="vagrant"
USER_SHELL="bash"
GROUP_NAME="vagrant"
GROUP_ID=1001
USER_SUDOERS=
GROUP_SUDOERS='
%vagrant ALL=(ALL:ALL) NOPASSWD: ALL
'

user_exists() {
    getent passwd "$1" >/dev/null 2>&1
}

get_user_id() {
    getent passwd "$1" | cut -d: -f3
}

get_user_home() {
    getent passwd "$1" | cut -d: -f6
}

get_user_gid() {
    getent passwd "$1" | cut -d: -f4
}

group_exists() {
    getent group "$1" >/dev/null 2>&1
}

get_GROUP_ID() {
    getent group "$1" | cut -d: -f3
}

uid_exists() {
    getent passwd | cut -d: -f3 | grep -Fxq "$1"
}

gid_exists() {
    getent group | cut -d: -f3 | grep -Fxq "$1"
}

gen_pass() {
    LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 32
}

get_shell() {
    shell="$1"
    if [ -z "$shell" ] || [ ! -f /etc/shells ]; then
        printf '%s' ""
    elif grep -Fxq "$shell" /etc/shells; then
        printf '%s' "$shell"
    else
        while IFS= read -r line; do
            if [ "$(basename "$line")" = "$shell" ]; then
                printf '%s' "$line"
                break
            fi
        done < /etc/shells
    fi
}

add_group() {
    [ -z "$GROUP_NAME" ] && return 0
    echo ">>> Creating group '$GROUP_NAME'${GROUP_ID:+ with gid '$GROUP_ID'}"

    if group_exists "$GROUP_NAME"; then
        if [ -z "$GROUP_ID" ]; then
            printf '\t%s\n' "group '$GROUP_NAME' exists"
            return 0
        elif [ "$(get_GROUP_ID $GROUP_NAME)" != "$GROUP_ID" ]; then
            printf '\t%s\n' "Error: group '$GROUP_NAME' id does not match requested '$GROUP_ID'"
            return 1
        fi
        printf '\t%s\n' "group '$GROUP_NAME' exists with id '$GROUP_ID'"
        return 0
    fi

    if [ -n "$GROUP_ID" ]; then
        group_arg="-g $GROUP_ID"
    fi

    case "$(uname -s)" in
        FreeBSD)
            pw groupadd -n "$GROUP_NAME" $group_arg
            ;;
        *)
            if command -v groupadd >/dev/null 2>&1; then
                groupadd $group_arg "$GROUP_NAME"
            else
                addgroup $group_arg "$GROUP_NAME"
            fi
    esac
    printf '\t%s\n' "created group '$GROUP_NAME' ${GROUP_ID:+ with gid '$GROUP_ID'}"
}

add_user() {
    [ -z "$USER_NAME" ] && return 0
    echo ">>> Creating user: $USER_NAME"

    if user_exists "$USER_NAME"; then
        if [ -z "$USER_ID" ]; then
            printf '\t%s\n' "user '$USER_NAME' exists"
            return 0
        elif [ "$(get_user_id $USER_NAME)" != "$USER_ID" ]; then
            printf '\t%s\n' "Error: user '$USER_NAME' id does not match requested '$USER_ID'"
            return 1
        fi
        printf '\t%s\n' "user '$USER_NAME' exists with id '$USER_ID'"
        return 0
    fi

    user_shell=$(get_shell "$USER_SHELL")

    group_flag="-g"
    gecos_flag="-c"
    home_flag="-d"
    name_flag=""
    case "$(uname -s)" in
        FreeBSD)
            cmd="pw user add -m"
            name_flag="-n"
            #pw user add -m $home_arg $gecos_arg $shell_arg $group_arg $uid_arg -n $USER_NAME
            ;;
        *)
            if command -v useradd >/dev/null 2>&1; then
                #useradd $home_arg $gecos_arg $shell_arg $group_arg $uid_arg $USER_NAME
                cmd="useradd -m"
            else # busybox
                #adduser -D $home_bb_arg $gecos_bb_arg $shell_arg $group_bb_arg $uid_arg $USER_NAME
                cmd="adduser -D"
                group_flag="-G"
                gecos_flag="-g"
                home_flag="-h"
            fi
    esac

    set --
    if [ -n "$USER_ID" ]; then
        set -- "$@" -u "$USER_ID"
        printf '\t%s\n' "uid: $USER_ID"
    fi
    if [ -n "$GROUP_NAME" ]; then
        set -- "$@" $group_flag "$GROUP_NAME"
        printf '\t%s\n' "group: $GROUP_NAME"
    fi
    if [ -n "$USER_GECOS" ]; then
        set -- "$@" $gecos_flag "$USER_GECOS"
        printf '\t%s\n' "gecos: $USER_GECOS"
    fi
    if [ -n "$USER_HOME" ]; then
        set -- "$@" $home_flag "$USER_HOME"
        printf '\t%s\n' "home: $USER_HOME"
    fi
    if [ -n "$user_shell" ]; then
        set -- "$@" -s "$user_shell"
        printf '\t%s\n' "shell: $user_shell"
    fi
    set -- "$@" $name_flag "$USER_NAME"
    $cmd "$@"

    user_password=${USER_PASS:-$(gen_pass)}
    if command -v chpasswd >/dev/null 2>&1; then
        echo "$USER_NAME:$user_password" | chpasswd
    else
        printf '%s\n' "$user_password" | pw usermod -n "$USER_NAME" -h 0
    fi
}

add_user_groups() {
    [ -z "$USER_NAME" ] && return 0
    [ -z "$USER_GROUPS" ] && return 0
    echo ">>> Adding user '$USER_NAME' to groups '$USER_GROUPS'..."
    if ! user_exists "$USER_NAME"; then
        printf '\t%s\n' "skipping user '$USER_NAME': not found"
        return 0
    fi
    for grp in $USER_GROUPS; do
        if ! group_exists "$grp"; then
            printf '\t%s\n' "skipping group '$grp': not found" >&2
        else
            case "$(uname -s)" in
                FreeBSD) pw groupmod -n "$grp" -m "$USER_NAME" ;;
                *)
                    if command -v usermod >/dev/null 2>&1; then
                        usermod -a -G "$grp" "$USER_NAME"
                    else
                        adduser "$USER_NAME" "$grp"
                    fi
                    ;;
            esac
         fi
    done
}

# Install SSH public key
setup_ssh_key() {
    if [ -z "$USER_NAME" ] || [ -z "$USER_SSH_PUB_KEY" ]; then
        return 0
    fi
    echo ">>> Setting up ssh public key..."

    if ! user_exists "$USER_NAME"; then
        printf '\t%s\n' "skipping user '$USER_NAME': not found"
        return 0
    fi

    user_home_dir=$(get_user_home "$USER_NAME")
    user_group_id=$(get_user_gid "$USER_NAME")

    key_dir="$user_home_dir/.ssh"
    mkdir -p "$key_dir"
    chmod 700 "$key_dir"
    # strip comment
    pub_key=$(printf '%s' "$USER_SSH_PUB_KEY" | cut -d ' ' -f 1,2)
    printf '%s\n' "$pub_key" >> "$key_dir/authorized_keys"
    chmod 600 "$key_dir/authorized_keys"
    chown -R "$USER_NAME":"$user_group_id" "$key_dir"
}

# Setup sudoers entries
setup_sudoers() {
    if [ -z "$USER_SUDOERS" ] && [ -z "$GROUP_SUDOERS" ]; then
        return 0
    fi
    echo ">>> Setting up sudoers..."
    for sudoers in /etc /usr/local/etc; do
        if [ -f "$sudoers/sudoers" ]; then
            sudoers_dir="$sudoers/sudoers.d"
            break
        fi
    done
    if [ -z "$sudoers_dir" ]; then
        printf '\t%s\n' "skipping: no sudoers found"
        return 0
    fi
    mkdir -m 750 -p "$sudoers_dir"
    if [ -n "$USER_SUDOERS" ] && [ -n "$USER_NAME" ]; then
        printf '%s\n' "$USER_SUDOERS" > "$sudoers_dir/user-$USER_NAME"
        chmod 440 "$sudoers_dir/user-$USER_NAME"
        printf '\t%s\n' "created $sudoers_dir/user-$USER_NAME"
    fi
    if [ -n "$GROUP_SUDOERS" ] && [ -n "$GROUP_NAME" ]; then
        printf '%s\n' "$GROUP_SUDOERS" > "$sudoers_dir/group-$GROUP_NAME"
        chmod 440 "$sudoers_dir/group-$GROUP_NAME"
        printf '\t%s\n' "created $sudoers_dir/group-$GROUP_NAME"
    fi
}

main() {
    add_group
    add_user
    add_user_groups
    setup_ssh_key
    setup_sudoers
}

main "$@"