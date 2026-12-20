#!/bin/sh

stow \
    dunst \
    fontconfig \
    fonts \
    foot \
    fzf \
    gdb \
    git \
    gnupg \
    gtk-2.0 \
    gtk-3.0 \
    i3 \
    mime \
    mpd \
    mplayer \
    ncmpcpp \
    nvim \
    opencode \
    pass-git-helper \
    polybar \
    scripts \
    shell \
    sway \
    tmux \
    wallpapers \
    waybar \
    xdg \
    xorg \
    zsh

(cd "$HOME/.local/share/nvim" && mkdir -p backup undo swap)
