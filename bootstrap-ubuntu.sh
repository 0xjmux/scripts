#!/bin/bash
# bootstrap.sh is a basic startup script for debian based linux machines, usually headless
# this script configures a few basic settings for both root and the current user
#    and installs my commonly used packages
# recommended to run as your user first and then root second so both are updated.
# jb, 2023 - 2026


basePackages="tmux vim neovim curl htop gnupg2 git tree lsof"
workstationPackages="ripgrep fzf ranger screen cmake graphviz gcc git-lfs rsync zsh libreadline-dev"

# configure_home appends basic .bashrc and .vimrc settings in the given home directory
# usage: configure_home <home_directory>
configure_home() {
    local homedir="$1"

    if [ -z "$homedir" ] || [ ! -d "$homedir" ]; then
        echo "configure_home: '$homedir' is not a directory" >&2
        return 1
    fi

    echo "export PS1='\[\e[31m\]\u@\h:\w\$ \[\e[0m\]'" >> "$homedir/.bashrc"
    echo "alias sl='ls $LS_OPTIONS'" >> "$homedir/.bashrc"
    echo "alias ll='ls $LS_OPTIONS -l'" >> "$homedir/.bashrc"
    echo "alias la='ls $LS_OPTIONS -la'" >> "$homedir/.bashrc"

    # vim setup
    touch "$homedir/.vimrc"
    echo "\" Basic vimrc " >> "$homedir/.vimrc"
    # spaces instead of tabs
    echo "set tabstop=4 shiftwidth=4 expandtab" >> "$homedir/.vimrc"
    # syntax highlighting
    echo "syntax on" >> "$homedir/.vimrc"
    # fixes coloring issues that occur sometimes in ssh
    echo "set background=dark" >> "$homedir/.vimrc"
    # enables line numbering
    echo "set number" >> "$homedir/.vimrc"
    # prevents possible security issue
    echo "set nomodeline" >> "$homedir/.vimrc"
    echo "$homedir .bashrc and .vimrc updated"
}



if [[ $EUID -eq 0 ]]; then
    # if run as root, we update the root settings and then install packages
    printf 'Configuring root user and then installing packages...!\n'
    configure_home "/root"

    apt update -y
    apt upgrade -y
    apt install $basePackages -y
    apt install $workstationPackages -y

else
    printf "Configuring user %s \n" "$USER"
    configure_home "$HOME"
    printf 'To install packages and configure root user settings, run this script as root\n'

    # download my ssh keys so they can be installed.
    #wget https://github.com/0xjmux.keys
fi
