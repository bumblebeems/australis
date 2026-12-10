#!/bin/bash
# Preinstall Flatpaks from Flathub at first boot

FLATPAKS=(
    app.fluxer.Fluxer                           # Official Fluxer client, an open source & federated Discord clone
    app.zen_browser.zen                         # Firefox based browser with a really good UX (vertical tabs, everything integrated into the sidebar)
    com.discordapp.Discord                      # Official Discord client. I need to be able to check in on my kittens at all times
    com.github.tchx84.Flatseal                  # Flatpak permissions manager
    com.heroicgameslauncher.hgl                 # Game launcher for Epic/GOG
    com.ktechpit.whatsie                        # Third-party whatsapp client
    com.spotify.Client                          # Official Spotify client
    com.vysp3r.ProtonPlus                       # GUI for managing custom Proton versions
    dev.geopjr.Collision                        # Hash viewing/verifying application
    io.github.DenysMb.Kontainer                 # Distrobox container management
    io.github.flattool.Warehouse                # Flatpak utilities (provides a GUI for managing remotes/repos)
    io.github.halfmexican.Mingle                # Google Emoji Kitchen for Linux
    io.github.weiteck.Lyricade                  # Finds lyrics for local music files
    io.github.plrigaux.sysd-manager             # GUI for managing systemd units (services, timers, sockets, etc)
    io.github.zarestia_dev.rclone-manager
    io.podman_desktop.PodmanDesktop             # GUI for managing Docker/Podman containers
    md.obsidian.Obsidian                        # Feature-packed note-taking app using markdown files
    org.chromium.Chromium                       # Google Chrome (Blink) without the proprietary google stuff, Sometimes sites don't work well with Zen/Firefox (Gecko)
    org.fedoraproject.MediaWriter               # Create bootable USBs
    org.fkoehler.KTailctl                       # Tailscale GUI
    org.gnome.Firmware                          # fwupd GUI
    org.jellyfin.JellyfinDesktop                # Official Jellyfin client. I've found the website doesn't always support certain things client side which the app doesn't have issues with
    app.rufin.rufin                             # Music player. Don't pass that white girl the aux!!! She ALWAYS plays incomprehensible "Adachi Rei" music!!!
    org.kde.gwenview                            # Image viewer, so I can look at all the pictures my Discord kittens send me
    org.kde.haruna                              # Video player, so I can watch all the vidoes my Discord kittens send me
    org.kde.kalk                                # Calculator, so I can calculate how many years in prison I'm getting thanks to my Discord kittens
    org.kde.kamoso                              # Take pictures of yourself in glorious 720p
    org.kde.kclock                              # It's a clock app, it has alarms and timers and stuff
    org.kde.kcolorchooser                       # Eyedropper tool for grabbing on-screen colours
    org.kde.kid3                                # Modify audio metadata
    org.kde.kolourpaint                         # It's like Microsoft Paint before they decided to add Copilot to it
    org.kde.krecorder                           # Voice recorder
    org.musicbrainz.Picard                      # Adds metatdata to and sorts local music collections
    org.kde.okular                              # Document viewer. I think it's useful for ebooks and comics?
    org.nicotine_plus.Nicotine                  # Soulseek client (P2P music sharing). There's lots of copyrighted music on here so be sure not to search for any of it!
    org.prismlauncher.PrismLauncher             # I am mining blocks and shit 'cause I'm in fucking Minecraft
    org.qbittorrent.qBittorrent                 # Torrent client. Seed your (legally obtained and redistributable) downloadds or you're a bum!
    org.signal.Signal                           # Encrypted messaging app. You can talk about crime and send nudes to people on here!
)

mkdir -p "$FPK_PREINSTALL_DIR"
for entry in "${FLATPAKS[@]}"; do
    app="${entry%%:*}"
    branch="${entry#*:}"
    [[ "$branch" == "$entry" ]] && branch="stable"
    printf '[Flatpak Preinstall %s]\nBranch=%s\n' "$app" "$branch" > "$FPK_PREINSTALL_DIR/$app.preinstall"
done
