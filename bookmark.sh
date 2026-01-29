#!/usr/bin/env bash

# Bash Bookmark
# A script to manage and quickly navigate to bookmarked paths and strings.

# Configuration
BM_FILE="${BM_FILE:-$HOME/.bookmark}"

# Ensure bookmark file exists
_bm_init() {
  [[ -f "$BM_FILE" ]] || touch "$BM_FILE"
}

# Display help message
_bm_help() {
  cat << EOF
NAME
    b - bookmark management
    c - change directory to a bookmark

USAGE
    b [option] [index | string]
    c [index | string]

    Source this script to use 'b' and 'c' commands:
    echo "source $(realpath "${BASH_SOURCE[0]}")" >> ~/.bashrc

OPTIONS
    f [file]           Set bookmark file
    a [path]           Add directory or string (default: current directory)
    l                  List bookmarks with index
    i [index]          Get bookmark by index
    g [string]         Search bookmarks matching string
    r [index]          Remove bookmark by index
    p                  Purge non-existent directory bookmarks
    h                  Show this help

EXAMPLES
    b a /media/cdrom   Add a directory
    b l                List bookmarks
    b cdrom            Search for "cdrom"
    c 1                Change to first bookmark
EOF
}

# List bookmarks with indices
_bm_list() {
  _bm_init
  awk '{print NR, $0}' "$BM_FILE"
}

# Add a new bookmark
_bm_add() {
  local item="${1:-$(pwd)}"
  _bm_init
  if grep -Fxq "$item" "$BM_FILE"; then
    echo "Bookmark already exists: $item"
  else
    echo "$item" >> "$BM_FILE"
  fi
  _bm_list
}

# Remove a bookmark by index
_bm_remove() {
  local index="$1"
  if [[ ! "$index" =~ ^[0-9]+$ ]]; then
    echo "Error: numeric index required" >&2
    return 1
  fi
  _bm_init
  local tmp_file
  tmp_file=$(mktemp)
  sed "${index}d" "$BM_FILE" > "$tmp_file" && mv "$tmp_file" "$BM_FILE"
  _bm_list
}

# Purge non-existent directory bookmarks
_bm_purge() {
  _bm_init
  local tmp_file
  tmp_file=$(mktemp)
  local count=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" =~ ^(https?|ftp):// ]]; then
      # Keep URLs
      echo "$line" >> "$tmp_file"
    elif [[ "$line" =~ ^/ ]]; then
      # Absolute path
      if [[ -e "$line" ]]; then
        echo "$line" >> "$tmp_file"
      else
        echo "Removing invalid path: $line"
        ((count++))
      fi
    else
      # Other strings, keep them
      echo "$line" >> "$tmp_file"
    fi
  done < "$BM_FILE"
  mv "$tmp_file" "$BM_FILE"
  echo "Purged $count invalid bookmarks."
  _bm_list
}

# Search for bookmarks
_bm_search() {
  _bm_init
  _bm_list | grep -i "$1"
}

# Get a single bookmark by index or search string
_bm_get_one() {
  _bm_init
  local query="$1"
  if [[ -z "$query" ]]; then
    return 1
  fi
  if [[ "$query" =~ ^[0-9]+$ ]]; then
    local count
    count=$(wc -l < "$BM_FILE")
    if (( query > 0 && query <= count )); then
      sed -n "${query}p" "$BM_FILE"
    else
      echo "Error: index $query out of range (1-$count)" >&2
      return 1
    fi
  else
    grep -iE -m 1 "$query" "$BM_FILE"
  fi
}

# Change directory to a bookmarked path
_bm_change_directory() {
  local bookmark
  bookmark=$(_bm_get_one "$1")
  if [[ -n "$bookmark" ]]; then
    if [[ -d "$bookmark" ]]; then
      # Use builtin cd
      builtin cd "$bookmark" || return
    else
      echo "Not a directory: $bookmark" >&2
      return 1
    fi
  else
    # Error already printed by _bm_get_one if index out of range
    # but for search with no match:
    if [[ ! "$1" =~ ^[0-9]+$ ]]; then
      echo "No bookmark matching: $1" >&2
    fi
    return 1
  fi
}

# Main management function
_bm_main() {
  case "$1" in
    f) export BM_FILE="$2" ;;
    a) _bm_add "$2" ;;
    l) _bm_list ;;
    i) _bm_get_one "$2" ;;
    g) _bm_search "$2" ;;
    r) _bm_remove "$2" ;;
    p) _bm_purge ;;
    h) _bm_help ;;
    *)
      if [[ -n "$1" ]]; then
        _bm_get_one "$1"
      else
        _bm_list
      fi
      ;;
  esac
}

# Handle sourcing vs execution
if [[ "$0" != "$BASH_SOURCE" ]]; then
  # Sourced: define aliases/functions for the shell
  alias b='_bm_main'
  alias c='_bm_change_directory'
else
  # Executed as script: run the main function
  _bm_main "$@"
fi
