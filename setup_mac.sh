set -xe 
# xcode-select --install
# install homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew update && brew upgrade
brew analytics off # turn off analytics

# Update Bash Version on Macs
brew install bash

# Raycast > Mac's Spotlight and like Alfred
brew install --cask raycast

# install spotify for music
brew install --cask spotify

# install f2 for batch filing renaming safely - https://github.com/ayoisaiah/f2?tab=readme-ov-file
brew install f2

# Better unix tool alternatives (from https://github.com/ibraheemdev/modern-unix) 
### bat = cat /w syntax highlighting and line numbers
### exa = ls  /w colors + git aware
### delta = diff /w syntax-aware diffs + colors
### duf = du + colors, organization, human readable
### broot = tree /w better organization 
### ripgrep = high performance + parallel grep
### mcfly = better ctrl-r bash history
### tldr = actually readable man pages
### choose = easier to use cut (sometimes) ... like regex splitting
### bottom = top with more info and graphs. (could also use gtop or glances)
### hyperfine = `time` but better /w parameters for benchmarking commands
### gping = ping /w a graph
### httpie = friendly + more terse curl alternative (curlie is like httpie+curl if that's preferred)
### dog = much nicer than dig command and more detailed
### z = a smart cd that auto-remembers where you went in the past and get you there fast
### gping = like ping with graphs
### font-hack-nerd-font = more glyphs for fonts. 
### gh = for the github cli
brew install bat exa git-delta duf broot ripgrep tldr bottom hyperfine gping httpie dog zoxide gping brew choose-rust mcfly font-hack-nerd-font gh

### fd = high performance find /w easier syntax
brew install fd

## Asitop - great dashboard for apple silicon; shows CPU, GPU, ANE, memory bandwidth in 1 view.
brew install asitop

## MTR (like a better tracert + ping)
brew install mtr

## RipGrep-all = ripgrep for non-text like pdfs
brew install rga

## Install powerline fonts also https://github.com/powerline since some zsh themes use those
(d=$(mktemp -d) && cd "$d" && git clone https://github.com/powerline/fonts.git --depth=1 && cd fonts && ./install.sh && rm -rf "$d")

## Another guide for powerpack zsh installation
# https://github.com/magicdude4eva/iterm-oh-my-zsh-powerlevel10k?tab=readme-ov-file

# Install Rust (and Cargo) with the official rustup installer only. Do NOT
# `brew install rust`/`rustup`: a Homebrew cargo on PATH ignores
# rust-toolchain.toml pins and breaks nightly-only builds (e.g. omp natives).
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile default
. "$HOME/.cargo/env" # now reload the cargo path

# Install a ripgrep output-compatible string replace (because sed is a headache sometimes)
#    https://blog.robenkleene.com/2023/12/26/introducing-rep-ren/
cargo install ren-find rep-grep

# pdf grep
brew install pdfgrep

# better bash/general autocomplete
# the replacement for Fig autocomplete after amazon bought it.
brew install amazon-q 

# AST-Grep for some tree-sitting code rewriting
brew install ast-grep

# Easily transfer an encrypted file to another computer via relay 
brew install croc

# Install a faster/lighter container runner than docker
brew install orbstack

# Install wireshark for analyzing packets
brew install --cask wireshark # the cli + gui
brew install --cask wireshark-chmodbpf # and additional capture interfaces

# [deprecated] Install iterm2 
# brew install --cask iterm2

# use ghostty instead of iterm2 ... supports image movement/etc better also
brew install --cask ghostty

# herdr - terminal workspace manager for AI coding agents (like tmux for coding agents)
# runs inside whatever terminal you already use (ghostty, tmux, kitty, wezterm, ...)
# https://herdr.dev
#
# brew builds herdr's deps (cmake/llvm/rust) from source when the Apple Command Line
# Tools are too old, which is slow and error-prone; use the prebuilt installer then.
HERDR_MIN_CLT="16.2" # min Command Line Tools version brew needs to build herdr from source
clt_version="$(pkgutil --pkg-info=com.apple.pkg.CLTools_Executables 2>/dev/null | awk '/^version:/{print $2}')"
clt_major_minor="$(printf '%s' "$clt_version" | awk -F. 'NF{print $1"."$2}')"
if [ -n "$clt_major_minor" ] && [ "$(printf '%s\n%s\n' "$HERDR_MIN_CLT" "$clt_major_minor" | sort -V | head -n1)" = "$HERDR_MIN_CLT" ]; then
  brew install herdr
else
  echo "Command Line Tools (${clt_version:-none}) is older than ${HERDR_MIN_CLT}; installing herdr via its prebuilt installer"
  curl -fsSL https://herdr.dev/install.sh | sh
fi

# make sure the herdr binary is on PATH (the prebuilt installer drops it in ~/.local/bin)
export PATH="$HOME/.local/bin:$PATH"

# omp (oh-my-pi) coding agent - https://omp.sh ; --binary avoids requiring bun >= 1.3.14
curl -fsSL https://omp.sh/install | sh -s -- --binary

# wire herdr into the coding agents you actually use (add more: herdr integration install <agent>)
# these need the agent's config dir to already exist
mkdir -p "$HOME/.config/opencode" "$HOME/.omp/agent/extensions"
herdr integration install opencode || true
herdr integration install omp || true

# OmniSearch - search workspaces, panes, and archived agent conversations (bound to cmd+o)
herdr plugin install RONNCC/herdr-omnisearch --yes

# enable OmniSearch archive search: index agent conversations (codex/claude/opencode/omp)
OMNISEARCH_CONFIG_DIR="$(herdr plugin config-dir herdr.omnisearch)"
if [ ! -f "$OMNISEARCH_CONFIG_DIR/config.ini" ]; then
  printf '[archive]\nenabled = true\n' > "$OMNISEARCH_CONFIG_DIR/config.ini"
fi

# OmniSearch keybindings for the herdr TUI (README-recommended; only if unset)
if [ ! -f "$HOME/.config/herdr/config.toml" ]; then
  mkdir -p "$HOME/.config/herdr"
  cat > "$HOME/.config/herdr/config.toml" <<'EOF'
[[keys.command]]
key = "cmd+o"
type = "plugin_action"
command = "herdr.omnisearch.open-live"
description = "OmniSearch"

[[keys.command]]
key = "cmd+shift+o"
type = "plugin_action"
command = "herdr.omnisearch.open-archive"
description = "ArchiveSearch"
EOF
fi

# Install jq and fx for json editing (fx is like interactive jq), gron makes json grep-able
brew install jq fx gron

# Install dasel for JQ/YQ for  JSON, YAML, TOML, XML and CSV with zero runtime dependencies
brew install dasel

# Install VLC
brew install --cask vlc

# Git autocompletion
cp /Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash /usr/local/etc/bash_completion.d

# Mac stuff: gnu version of grep and coreutils (e.g. gnuhead); this is because mac's have slightly different versions /w different options shipped.
brew install grep coreutils findutils wget telnet

# also then install moreutils which has vidir and execsnoop (https://jpospisil.com/2023/12/19/the-hidden-gems-of-moreutils)
# but we also want gnu parallel and these break each other (https://superuser.com/questions/545889/how-can-i-install-gnu-parallel-alongside-moreutils)
brew unlink moreutils
brew install parallel
brew link --overwrite moreutils
brew unlink parallel
brew link --overwrite parallel


# uv manages python versions, venvs and python CLI "apps" (replaces pipx/pipenv/pyenv).
brew install uv
# zshrc loads ~/.zfunc via fpath instead of running an eval at every shell startup.
mkdir -p "$HOME/.zfunc" && uv generate-shell-completion zsh > "$HOME/.zfunc/_uv"

# Install "toolong" terminal log viewer (https://github.com/Textualize/toolong)
#    this is good for really long/wide log files where you can search and tail them.
uv tool install toolong

# Plague browser router (Lightpanda/Patchright/Cloak/Chrome) - https://github.com/weaion-labs/plague
#    replaces the Obscura MCP server; exposes fetch/read/act/snapshot tools to omp over stdio.
uv tool install --python 3.12 "plague-browser[stealth] @ git+https://github.com/weaion-labs/plague"
PLAGUE_PY="$(uv tool dir)/plague-browser/bin/python"
plague doctor --install        # Lightpanda nightly -> ~/.cache/plague/bin
"$PLAGUE_PY" -m playwright install chromium
"$PLAGUE_PY" -m patchright install chromium

# register Plague as an omp MCP server (idempotent; drops the old obscura entry)
mkdir -p "$HOME/.omp/agent"
"$PLAGUE_PY" - <<'EOF'
import json, os, sys
p = os.path.expanduser("~/.omp/agent/mcp.json")
cfg = json.load(open(p)) if os.path.exists(p) else {}
servers = cfg.setdefault("mcpServers", {})
servers.pop("obscura", None)
servers["plague"] = {"command": sys.executable, "args": ["-m", "plague.mcp_server"]}
json.dump(cfg, open(p, "w"), indent=2)
EOF

# use repomix instead of onefilellm since the latter is not well suited as a on-the-fly util.
# repomix packs repo into an xml you can give to an llm.
brew install repomix

# Mosh > SSH for intermittent connectivity ( *cough* bart)
brew install mosh

# Install rclone
sudo -v ; curl https://rclone.org/install.sh | sudo bash # the brew formula doesn't install the FUSE drivers needed

# Install dos2unix used you have windows line endings accidentally (\r\n) instead of unix (\n)
brew install dos2unix

## Install fzf fuzzy command line searching + auto complete
brew install fzf
$(brew --prefix)/opt/fzf/install

# google sheets editing and also using pandas connector
pip install gspread gspread-pandas

## Install X11 Server to allow X11 Forwarding
brew install --cask xquartz

## Install mac bluetooth cli
brew install blueutil

## Install sshfs to allow mounting remote directories
# this may fail depending on privileges, so you may need to install manually from https://github.com/osxfuse/sshfs/releases
brew install --cask osxfuse && brew install sshfs 

# General Brew Package Installs
brew install wget watch automake iproute2mac bash-completion docker-clean git perl terminal-notifier xclip tmux reattach-to-user-namespace 

# B

# TOP for cpu and for gpu respectively
brew install htop nvtop

# Install git LFS
# esbuild = fast builder for the js ecosystem
brew install git-lfs esbuild

# install handbrake for video converting (mov->mp4)
# https://handbrake.fr/

# Install bashmarks
pushd .; cd /tmp; git clone https://github.com/huyng/bashmarks.git && cd bashmarks && make install && cd .. && rm -rf bashmarks; popd; 

# Install diff sitter - an AST based diff tool
brew tap afnanenayet/tap
brew install diffsitter

# Weird protobuf you need to decode? Use this
# also website of it: https://mattprecious.github.io/protogram/
brew install mattprecious/repo/protogram

# Install diff-so-fancy
brew install diff-so-fancy
git config --global core.pager "diff-so-fancy | less --tabs=4 -RFX"
git config --global color.ui true
git config --global color.diff-highlight.oldNormal    "red bold"
git config --global color.diff-highlight.oldHighlight "red bold 52"
git config --global color.diff-highlight.newNormal    "green bold"
git config --global color.diff-highlight.newHighlight "green bold 22"
git config --global color.diff.meta       "yellow"
git config --global color.diff.frag       "magenta bold"
git config --global color.diff.commit     "yellow bold"
git config --global color.diff.old        "red bold"
git config --global color.diff.new        "green bold"
git config --global color.diff.whitespace "red reverse"

# hexyl is a really nice hex data viewer
# there's also ImHex though
brew install hexyl

# Install .bashrc + .vimrc
curl -o ~/.bashrc https://raw.githubusercontent.com/RONNCC/startbox/master/.bashrc
curl -o ~/.vimrc https://raw.githubusercontent.com/RONNCC/startbox/master/.vimrc
curl -o ~/.tmux.conf https://raw.githubusercontent.com/RONNCC/startbox/master/.tmux.conf

# Download git commit message template
curl -o ~/.git-commit-message-template https://raw.githubusercontent.com/RONNCC/startbox/master/.vimrc https://raw.githubusercontent.com/RONNCC/startbox/master/.git-commit-message-template

# Install Vundle and Plugins
git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
vim +PluginInstall +qall

# Install the Tailscale app for private VPNs
brew install mas # install mac app store cli
mas install 1475387142 # install tailscale app

# Install git fix-last
curl -o ~/.git-fixlast.sh https://raw.githubusercontent.com/RONNCC/startbox/master/git-fixlast.sh

# Install tmux plugin manager
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# SpyQL is used for data slicing with a SQL/Python mishmash dialect
uv tool install spyql --with orjson

###
# Install npm and my onetab syncer because chrome leveldb writes corrupt data, hangs, and then I lose data
###
# One toolchain manager: mise (official binary, not brew; macOS 14 is brew Tier 3 and brew maven/gradle pull a second JDK).
# Do NOT brew install node, pnpm, fnm, bun, maven, gradle, openjdk or temurin.
[ -x ~/.local/bin/mise ] || curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"
for t in node java bun; do mise settings add idiomatic_version_file_enable_tools "$t"; done
mise settings set not_found_auto_install false
mise use -g --pin node@24 pnpm@10 java@temurin-21 maven@3 bun@1.4.5 npm:@anthropic-ai/claude-code npm:neonctl npm:repomix
grep -q 'mise activate zsh --shims' ~/.zprofile 2>/dev/null || cat >> ~/.zprofile <<'EOF'
eval "$($HOME/.local/bin/mise activate zsh --shims)"
export JAVA_HOME="$HOME/.local/share/mise/installs/java/temurin-21"
EOF
# shellcheck disable=SC2016
grep -q 'mise/shims' ~/.zshenv 2>/dev/null || echo 'export PATH="$HOME/.local/share/mise/shims:$PATH"' >> ~/.zshenv
# temurin-21 is a stable symlink mise maintains; zshenv gives non-login `zsh -c` a JAVA_HOME
# shellcheck disable=SC2016
grep -q 'JAVA_HOME' ~/.zshenv 2>/dev/null || echo 'export JAVA_HOME="$HOME/.local/share/mise/installs/java/temurin-21"' >> ~/.zshenv
# mise skips npm postinstall; this hook runs claude-code's install.cjs on every install/repair
# shellcheck disable=SC2016
mise config set -f ~/.config/mise/config.toml 'tools."npm:@anthropic-ai/claude-code".postinstall' 'node "$MISE_TOOL_INSTALL_PATH/node_modules/@anthropic-ai/claude-code/install.cjs"'
mise install --force npm:@anthropic-ai/claude-code  # reinstall so the hook runs for the first install
# Must come after any path=( ... ) rebuild in ~/.zshrc
# shellcheck disable=SC2016
grep -q 'mise activate zsh)' ~/.zshrc 2>/dev/null || echo 'eval "$($HOME/.local/bin/mise activate zsh)"' >> ~/.zshrc
# Gradle must use the mise JDK, not download its own
mkdir -p ~/.gradle
grep -qs '^org.gradle.java.installations.auto-download=' ~/.gradle/gradle.properties || echo 'org.gradle.java.installations.auto-download=false' >> ~/.gradle/gradle.properties
# Optional: register the JDK with /usr/libexec/java_home (needs sudo)
if [ "${MISE_JAVA_HOME_REGISTER:-0}" = 1 ]; then
  # stable temurin-21 symlink, so it survives JDK patch upgrades
  sudo mkdir -p /Library/Java/JavaVirtualMachines/mise-temurin-21.jdk
  sudo ln -sfn "$HOME/.local/share/mise/installs/java/temurin-21/Contents" /Library/Java/JavaVirtualMachines/mise-temurin-21.jdk/Contents
fi
npm install -g @ronncc/onetab-syncer
# Now run it automatically via crontab
crontab -l | { cat; echo $'00 15 * * 1,3,5 osascript -e \'quit app "Chrome"\'; $HOME/.local/share/mise/shims/onetab-syncer sync && ( "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"  --restore-last-session > /dev/null &);' ; } | crontab -
