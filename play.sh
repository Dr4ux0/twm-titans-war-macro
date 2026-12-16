#!/bin/sh
# $twm_dir/play.sh
# shellcheck shell=busybox
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0

SCRIPT_PATH="$(realpath "$0")"

test_twm_dir()
{
    dirname "$SCRIPT_PATH"
}

test_run_mode()
{
    case "$1" in
        *-cl*) echo "-cl" ;;
        *-cv*) echo "-cv" ;;
        *) echo "-boot" ;;
    esac
}

test_syntax()
{
    sh -n "$SCRIPT_PATH" 2> /dev/null
}

# Function twm_dir movida para topo (era aninhada no subshell)
_twm_dir()
{
    case "$1" in
        c) dirname "$SCRIPT_PATH" | sed 's#/[^/]*$#/.ueliton/twm#' ;;
        *) dirname "$SCRIPT_PATH" ;;
    esac
}

# Function run_mode movida para topo (era aninhada no subshell)
_run_mode()
{
    _cmd_args=""
    case "$RUN" in
        *-cl*)
            _cmd_args="-cl"
            ;;
        *-cv*)
            _cmd_args="-cv"
            ;;
        *)
            echo "-boot" > "$(_twm_dir c)/runmode_file"
            _cmd_args="-boot"
            ;;
    esac

    chmod 0755 "$(_twm_dir)/twm.sh"
    "$(_twm_dir)/twm.sh" "$_cmd_args"
    unset _cmd_args
}

[ "$1" = "--test" ] && {
    result1=$(test_twm_dir)
    result2=$(test_run_mode "-cl")
    result3=$(test_run_mode "-cv")
    result4=$(test_run_mode "")
    result5=$(test_syntax)
    [ "$result1" = "/data/data/com.termux/files/home/twm" ] \
        && [ "$result2" = "-cl" ] \
        && [ "$result3" = "-cv" ] \
        && [ "$result4" = "-boot" ] \
        && [ -z "$result5" ] && echo "OK" || echo "FAIL"
    exit 0
}

[ "$1" != "--test" ] && [ -z "$EVAL_MODE" ] && {
    (
        RUN="$1"
        mkdir -p "$(_twm_dir c)"
        echo "$RUN" > "$(_twm_dir c)/runmode_file"

        while true; do
            pidf=$(jobs -l | sed -n '1s/.* \([0-9]*\) .*/\1/p' | grep "twm.sh")
            until [ -z "${pidf}" ]; do
                kill -9 "${pidf}" 2> /dev/null
                pidf=$(jobs -l | sed -n '1s/.* \([0-9]*\) .*/\1/p' | grep "twm.sh")
                sleep 1
            done

            _run_mode
            sleep 0.1
        done

        unset RUN
    )
}
