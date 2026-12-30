#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
BREWFILE="$DOTFILES_DIR/brewfile/.config/brewfile/Brewfile"

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is not installed." >&2
  exit 1
fi

tmpfile="$(mktemp)"
trap 'rm -f "$tmpfile"' EXIT

requested_formulae="$(brew leaves --installed-on-request)"
installed_casks="$(brew list --cask | sed 's/^docker$/docker-desktop/')"
installed_taps="$(brew tap | grep -vE '^homebrew/(core|cask|bundle|services)$' || true)"
existing_casks=""
if [ -f "$BREWFILE" ]; then
  existing_casks="$(sed -n 's/^cask "\(.*\)"$/\1/p' "$BREWFILE")"
fi

in_list() {
  local needle="$1"
  local haystack="$2"
  printf '%s\n' "$haystack" | grep -qx "$needle"
}

emit_group() {
  local title="$1"
  shift
  local wrote_header=0
  local package
  for package in "$@"; do
    if in_list "$package" "$requested_formulae" || brew list --formula "$package" >/dev/null 2>&1; then
      if [ "$wrote_header" -eq 0 ]; then
        echo "# --- $title ---"
        wrote_header=1
      fi
      echo "brew \"$package\""
      requested_formulae="$(printf '%s\n' "$requested_formulae" | grep -vx "$package" || true)"
    fi
  done
  if [ "$wrote_header" -eq 1 ]; then
    echo
  fi
}

{
  echo "# Homebrew packages for this machine."
  echo "# Keep this file limited to taps, requested formulae, and casks."
  echo "# Refresh it with: mise run brew:dump"
  echo

  echo "# --- Taps ---"
  if [ -n "$installed_taps" ]; then
    printf '%s\n' "$installed_taps" | sed 's/^/tap "/; s/$/"/'
  fi
  echo

  emit_group "Shell and core CLI" bash bash-completion@2 coreutils findutils fzf gnu-sed moreutils neovim reattach-to-user-namespace ripgrep stow tmux tree vim watch wget zsh
  emit_group "Search, files, and docs" ack bat fd glow jq lynx nb rename tree-sitter tree-sitter-cli
  emit_group "Git" bfg git git-filter-repo git-lfs glab lefthook
  emit_group "Languages and runtimes" cocoapods erlang go go@1.24 mise perl pipx python@3.10 ruby virtualenv yarn
  emit_group "Kubernetes, cloud, and infra" cloud-sql-proxy colima dive helm k6 k9s kube-ps1 kubectx kubernetes-cli minikube podman saml2aws sops tektoncd-cli temporal
  emit_group "Databases" libpq postgresql@16 redis
  emit_group "Build tools and libraries used directly" automake berkeley-db jpeg libffi libpthread-stubs libtermkey libvterm ncurses nghttp2 openssl@1.1 pcre protobuf protobuf@21 zlib
  emit_group "Security, network, and reverse engineering" adns betterleaks binutils binwalk cifer dex2jar dns2tcp fcrackzip foremost gnupg gnupg@2.2 hydra john knock openssh pass pwgen rtk socat sqlmap ssdeep ssh-copy-id tcpflow tcpreplay tcptrace ucspi-tcp vbindiff
  emit_group "Media, docs, and desktop helpers" docutils ffmpeg gnumeric gobject-introspection goose graphviz guile imagemagick itstool msgpack pigz pitchfork pngcheck pv qrencode qt@5 rarian rlwrap screen six speedtest-cli wemux woff2 xclip xmlto xpdf
  emit_group "macOS window management" asmvik/formulae/skhd asmvik/formulae/yabai

  if [ -n "$requested_formulae" ]; then
    echo "# --- Other requested formulae ---"
    printf '%s\n' "$requested_formulae" | sed '/^$/d' | sed 's/^/brew "/; s/$/"/'
    echo
  fi

  echo "# --- Casks ---"
  {
    printf '%s\n' "$installed_casks"
    printf '%s\n' "$existing_casks"
  } | sed '/^$/d' | sort -u | sed 's/^/cask "/; s/$/"/'
} > "$tmpfile"

mv "$tmpfile" "$BREWFILE"
echo "Wrote $BREWFILE"
