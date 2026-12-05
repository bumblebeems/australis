#!/bin/bash
# https://github.com/terrapkg/packages

REPO=terra

PACKAGES=(
    amdgpu_top          # monitor for radeon GPUs
    bitwarden-cli       # cli password manager
    luciole-nightly     # file manager from noctalia devs
    noctalia-greeter    # greeter for noctalia
    steam               # video games
    starship            # shell prompt
    umbriel-nightly     # WM from noctalia devs
)

dnf5 -y install "${MULTIMEDIA_REPO_OPTS[@]}" --from-repo="$REPO" "${PACKAGES[@]}"
