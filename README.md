# Bash Bookmark

## Description

A simple and efficient script for storing and quickly navigating to directories, URLs, and other strings in Linux. It works similarly to `pushd` and `popd` but with persistent storage and easy searching.

## Features

- **Store strings**: Save paths, URLs, or any text for quick retrieval.
- **Quick Navigation**: Jump to bookmarked directories instantly.
- **Search**: Case-insensitive search through your bookmarks.
- **Duplicate Prevention**: Automatically detects and prevents adding duplicate bookmarks.
- **Purge**: Quickly clean up bookmarks that point to non-existent directories while keeping URLs and other strings.
- **No Dependencies**: Uses only standard core utilities (`bash`, `awk`, `sed`, `grep`).

## Installation

Add the following line to your `~/.bashrc` or `~/.zshrc` file:

```bash
source /path/to/bookmark.sh
```

Restart your terminal or run `source ~/.bashrc`.

## Usage

### Commands

- `b`: Bookmark management (List, Add, Remove, Search, Purge)
- `c`: Change directory to a bookmark

### Options for `b`

| Option | Argument | Description |
| :--- | :--- | :--- |
| `a` | `[path]` | Add a bookmark (defaults to current directory) |
| `l` | | List all bookmarks with their indices |
| `r` | `[index]` | Remove a bookmark by its index |
| `g` | `[string]`| Search for bookmarks matching the string |
| `p` | | Purge bookmarks pointing to non-existent directories |
| `f` | `[file]` | Set a custom bookmark file for the current session |
| `h` | | Show help message |

### Examples

```bash
# Add current directory
b a

# Add a specific directory
b a /var/log

# Add a URL
b a https://github.com

# List bookmarks
b l
# Output:
# 1 /home/user/projects
# 2 /var/log
# 3 https://github.com

# Change directory to bookmark #1
c 1

# Change directory to a bookmark matching "log"
c log

# Search for bookmarks containing "git"
b g git

# Remove the second bookmark
b r 2

# Clean up dead directory bookmarks
b p
```

## Configuration

By default, bookmarks are stored in `~/.bookmark`. You can override this by setting the `BM_FILE` environment variable in your shell profile:

```bash
export BM_FILE="$HOME/.my_bookmarks"
```
