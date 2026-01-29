#!/usr/bin/env bash

# Test script for bookmark.sh

SCRIPT="./bookmark.sh"
export BM_FILE="./tests/test_bookmarks"

# Helper to clean up
cleanup() {
  rm -f "$BM_FILE"
}

# Helper to run script
run_bm() {
  bash "$SCRIPT" "$@"
}

# Setup
mkdir -p tests
cleanup
touch "$BM_FILE"

echo "Running tests..."

# Test 1: Add a bookmark
echo "Test 1: Add a bookmark"
run_bm a /tmp > /dev/null
if grep -q "/tmp" "$BM_FILE"; then
  echo "  Pass: Added /tmp"
else
  echo "  Fail: Failed to add /tmp"
fi

# Test 2: List bookmarks
echo "Test 2: List bookmarks"
output=$(run_bm l)
if [[ "$output" == *"1 /tmp"* ]]; then
  echo "  Pass: List contains /tmp"
else
  echo "  Fail: List output: $output"
fi

# Test 3: Add duplicate (Expect failure or no change if implemented)
echo "Test 3: Add duplicate"
run_bm a /tmp > /dev/null
count=$(wc -l < "$BM_FILE")
if [ "$count" -eq 1 ]; then
  echo "  Pass: Duplicate not added (if implemented) or already handled"
else
  echo "  Note: Duplicate added (current behavior). Count: $count"
fi

# Test 4: Search bookmark
echo "Test 4: Search bookmark"
run_bm a /home > /dev/null
output=$(run_bm g home)
if [[ "$output" == *"/home"* ]]; then
  echo "  Pass: Search found /home"
else
  echo "  Fail: Search output: $output"
fi

# Test 5: Get by index
echo "Test 5: Get by index"
output=$(run_bm i 2)
if [[ "$output" == "/home" ]]; then
  echo "  Pass: Get by index 2 returned /home"
else
  echo "  Fail: Get by index 2 returned: $output"
fi

# Test 6: Remove bookmark
echo "Test 6: Remove bookmark"
run_bm r 1 > /dev/null
if ! grep -q "/tmp" "$BM_FILE"; then
  echo "  Pass: Removed /tmp"
else
  echo "  Fail: /tmp still in bookmark file"
fi

# Test 7: Add URL
echo "Test 7: Add URL"
run_bm a "https://google.com" > /dev/null
if grep -q "https://google.com" "$BM_FILE"; then
  echo "  Pass: Added URL"
else
  echo "  Fail: Failed to add URL"
fi

# Test 8: Purge invalid paths (New feature)
echo "Test 8: Purge invalid paths"
run_bm a "/non/existent/path" > /dev/null
# We expect URLs to remain, but non-existent paths to be removed if we run 'p' or 'purge'
# (Not implemented yet, so it should fail or do nothing)
run_bm p > /dev/null 2>&1
if grep -q "/non/existent/path" "$BM_FILE"; then
  echo "  Note: Purge not yet implemented or didn't remove invalid path"
else
  echo "  Pass: Purge removed invalid path"
fi

cleanup
echo "Tests completed."
