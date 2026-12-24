#!/bin/sh
set -eu

REPO=https://github.com/eznix86/undermind

die() { echo "undermind install: $*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }

target() {
  os=$(uname -s) cpu=$(uname -m)
  case $cpu in
    amd64) cpu=x86_64 ;;
    aarch64) cpu=arm64 ;;
  esac
  case $os-$cpu in
    Linux-x86_64 | Linux-arm64) echo "linux-$cpu" ;;
    Darwin-arm64) echo macos-arm64 ;;
    Darwin-x86_64)
      # Under Rosetta, uname reports the CPU of the translated shell.
      [ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" = 1 ] ||
        die "there is no binary for Intel Macs, build from source: $REPO"
      echo macos-arm64
      ;;
    *) die "there is no binary for $os on $cpu" ;;
  esac
}

release_url() {
  if [ -n "${UNDERMIND_BASE_URL:-}" ]; then
    echo "${UNDERMIND_BASE_URL%/}"
  elif [ -n "${UNDERMIND_VERSION:-}" ]; then
    echo "$REPO/releases/download/$UNDERMIND_VERSION"
  else
    echo "$REPO/releases/latest/download"
  fi
}

default_directory() {
  if [ -d /usr/local/bin ] && [ -w /usr/local/bin ]; then
    echo /usr/local/bin
  else
    echo "${HOME:?set HOME or INSTALL_PATH}/.local/bin"
  fi
}

fetch() {
  if has curl; then
    curl -fsSL -o "$2" "$1"
  else
    wget -q -O "$2" "$1"
  fi || die "cannot download $1"
}

sha256() {
  if has sha256sum; then
    sha256sum "$1"
  else
    shasum -a 256 "$1"
  fi | awk '{ print $1 }'
}

verify() {
  expected=$(awk -v name="$2" '$2 == name || $2 == "*" name { print $1 }' "$1/SHA256SUMS")
  [ -n "$expected" ] || die "SHA256SUMS has no entry for $2, nothing installed"
  [ "$(sha256 "$1/$2")" = "$expected" ] || die "checksum mismatch for $2, nothing installed"
}

main() {
  has curl || has wget || die "curl or wget is required"
  has sha256sum || has shasum || die "sha256sum or shasum is required"
  asset=undermind-$(target)
  url=$(release_url)
  directory=${INSTALL_PATH:-$(default_directory)}
  directory=${directory%/}
  binary=$directory/undermind

  mkdir -p "$directory" || die "cannot create $directory, set INSTALL_PATH"
  [ -w "$directory" ] || die "cannot write to $directory, set INSTALL_PATH"
  [ ! -d "$binary" ] || die "$binary is a directory"

  work='' staged=''
  trap 'rm -rf "$work" "$staged"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM HUP
  work=$(mktemp -d "${TMPDIR:-/tmp}/undermind.XXXXXX")

  fetch "$url/$asset" "$work/$asset"
  fetch "$url/SHA256SUMS" "$work/SHA256SUMS"
  verify "$work" "$asset"

  # A rename in the same directory is safe while the old binary runs.
  staged=$(mktemp "$directory/.undermind.XXXXXX")
  cp "$work/$asset" "$staged"
  chmod 755 "$staged"
  mv -f "$staged" "$binary"

  echo "installed $binary"
  case :$PATH: in
    *":$directory:"*) ;;
    *) echo "add it to your PATH: export PATH=\"$directory:\$PATH\"" ;;
  esac
}

main
