fish_add_path ~/bin ~/.local/bin ~/.dotnet/tools
fish_add_path $HOME/.npm-global/bin
fish_add_path $HOME/.local/share/solana/install/active_release/bin

# Go toolchain (upstream tarball in /usr/local/go, not the apt package) + `go install` binaries.
# apt pins golang-go to an old release. Install/upgrade (latest at https://go.dev/dl/):
#   curl -LO https://go.dev/dl/goX.Y.Z.linux-amd64.tar.gz
#   sudo apt remove golang-go golang-src   # only if the apt version is present
#   sudo rm -rf /usr/local/go; and sudo tar -C /usr/local -xzf goX.Y.Z.linux-amd64.tar.gz
fish_add_path /usr/local/go/bin $HOME/go/bin

# Android SDK — Android Studio is installed as a Flatpak, but the SDK itself
# lives on the host, so host tools (gradle, expo, adb) need these.
set -gx ANDROID_HOME $HOME/Android/Sdk
set -gx ANDROID_SDK_ROOT $ANDROID_HOME

# platform-tools must win over /usr/bin/adb, which the apt package
# `google-android-platform-tools-installer` provides at an older version
# (35.0.0 vs the SDK's 37.0.0). Two adb versions fighting over port 5037 is
# what leaves a device stuck `offline`. $fish_user_paths precedes the system
# paths, so adding it here is enough.
fish_add_path $ANDROID_HOME/platform-tools

# Absent until "Android SDK Command-line Tools" is installed from Android
# Studio's SDK Manager (provides sdkmanager/avdmanager); guarded so
# fish_add_path does not warn about a missing directory.
if test -d $ANDROID_HOME/cmdline-tools/latest/bin
    fish_add_path $ANDROID_HOME/cmdline-tools/latest/bin
end

abbr sl "screen -ls"
abbr r "rsync -poghb --backup-dir=/tmp/rsync -e /dev/null --progress"
abbr op "xdg-open"
abbr hserver "python3 -m http.server"
abbr l 'ls -lA'
abbr v nvim
abbr weather "curl wttr.in"

alias G 'grep -E -i --color'
abbr L less
abbr X0 'xargs -0'

# drop long lines
abbr NOLL 'ut -c1-200'

# git
abbr gs "git status"
abbr ga "git add -A"
abbr ss 'git stash save -u'
abbr sp 'git stash pop'
abbr c 'git checkout'
abbr amendall "git add -A; and git commit --amend -C HEAD"

# LVM
abbr snap-start 'sudo lvcreate -s -n snap -L 20G /dev/elementary-vg/root'
abbr snap-revert 'sudo lvconvert --merge /dev/mapper/elementary--vg-snap'
abbr snap-persist 'sudo lvremove /dev/mapper/elementary--vg-snap'

# Docker
abbr d 'docker'
abbr di 'docker images'
abbr dc 'docker compose'
abbr dps 'docker ps'
abbr dr 'docker run --rm'
abbr dkrc 'docker kill (docker ps -q)' # kill running containers
abbr dsc 'docker rm -v (docker ps -a -q -f status=exited)' # delete stopped containers
abbr ddi 'docker rmi (docker images -q -f dangling=true)' # delete dangling images
abbr ddv 'docker volume rm (docker volume ls -q -f dangling=true)' # delete dangling volumes
abbr dst 'docker stats --format "table {{.Name}}\t{{.Container}}\t{{.CPUPerc}}"'

# kubens autocompletion
abbr k 'kubectl'
abbr kl 'kubectl logs -f --tail=300'
complete --command kubens --arguments '(kubens)'

# dotnet
abbr dn 'dotnet'

# Wayland - force native Wayland for GTK, Qt, and Electron apps
set -gx GDK_BACKEND wayland
set -gx QT_QPA_PLATFORM wayland
set -gx ELECTRON_OZONE_PLATFORM_HINT wayland

# Deno
set -gx DENO_INSTALL ~/.deno

# AI
abbr x "codex"
abbr cv "claude"
abbr cop "copilot --disable-builtin-mcps --allow-all-paths --allow-all-tools"

# Turnip
abbr tip turnip
set -gx AWS_PROFILE default-mfa

# Dir history (absolute paths, persistent)
source ~/.config/fish/functions/__log_dir.fish
bind \cg 'fcd; commandline -f repaint'

# Ctrl+Z at the prompt brings the last stopped job back, so Ctrl+Z toggles a program
# in and out of the background; what is typed on the command line is kept. The
# tmux fg button relies on it.
bind \cz 'fg 2>/dev/null; commandline -f repaint'

# Node: newest version nvm has installed (globs sort numerically, so v24 > v9).
# Prepending to PATH (not fish_user_paths) keeps it ahead of ~/.npm-global/bin.
# `nvm` (functions/nvm.fish) just forwards to bash, so after `nvm install` open
# a new shell to pick the version up.
set -l __node_bins $HOME/.nvm/versions/node/*/bin
set -q __node_bins[1]; and set -gx PATH $__node_bins[-1] $PATH

# Pager: mouse-wheel scrolling in less (git diff via delta, man, `L`). less has
# supported --mouse since 5.07; it is off by default. -R keeps delta's colours,
# --wheel-lines sets how far one notch scrolls. While --mouse is on less owns
# the mouse, so click-dragging to select text needs Shift held.
set -gx LESS '-R --mouse --wheel-lines=3'

# Highlights that read in both the light and dark terminal themes: reverse video
# swaps the theme's own text and background. The defaults put a brblack background
# under default-colored text, unreadable once brblack is the light theme's grey
# (kitty/elementary-light.conf). Globals here override the universal variables.
set -g fish_color_search_match --reverse
set -g fish_color_selection --reverse
