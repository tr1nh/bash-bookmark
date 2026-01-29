#!/usr/bin/env bash

SCRIPT="./bookmark.sh"
export BM_FILE="./test_bookmarks"

# Reset bookmark file
rm -f "$BM_FILE"
touch "$BM_FILE"

echo "--- Testing Add ---"
bash "$SCRIPT" a /tmp
bash "$SCRIPT" a /home
bash "$SCRIPT" a "https://google.com"

echo "--- Testing List ---"
bash "$SCRIPT" l

echo "--- Testing Get by Index ---"
bash "$SCRIPT" i 2

echo "--- Testing Get by Search ---"
bash "$SCRIPT" g google

echo "--- Testing Shorthand Search ---"
bash "$SCRIPT" tmp

echo "--- Testing Remove ---"
bash "$SCRIPT" r 1
bash "$SCRIPT" l

rm -f "$BM_FILE"
