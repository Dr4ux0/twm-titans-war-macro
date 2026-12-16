#!/bin/sh
SCNA="$1"
if [ -z "$SCNA" ]; then
    echo "Script name?"
    SCNA=$(dd bs=1024 count=1 2> /dev/null)
fi
cd /data/data/com.termux/files/home/twm

shfmt -s -p -i 4 -ci -fn -sr -bn "$SCNA" 2> /dev/null || {
    echo "shfmt FAIL"
    exit 1
}
shellcheck -s busybox "$SCNA" 2> /dev/null || {
    echo "shellcheck FAIL"
    exit 1
}
if grep -q -E 'git (fetch|merge|commit|push)' "$SCNA" 2> /dev/null; then
    echo "skipped (contains git operations)"
    exit 0
fi
EVAL_MODE=1 eval "$(sed '/^#/d; s/ \#.*//' $SCNA 2> /dev/null)" 2>&1 | head -n 1 && echo "eval OK" || echo "eval FAILED"
