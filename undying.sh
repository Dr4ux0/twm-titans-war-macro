# $twm_dir/undying.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0

# shellcheck disable=SC2154
undying_fight()
{
    cd "$TMP" || return

    #/enterFight
    local LA=5 # hit interval

    cf_access()
    {
        grep -o -E '/undying/(hit|mana)/[?][r][=][0-9]+' "$TMP/SRC" | sed -n '1p' > HITMANA 2> /dev/null

        if grep -q -o 'out_gate' "$TMP/SRC"; then
            #/view
            printf "\n     🙇‍ "
            w3m -dump -T text/html "$TMP/SRC" | head -n 18 | sed '0,/^\([a-z]\{2\}\)[[:space:]]\([0-9]\{1,6\}\)\([0-9]\{2\}\):\([0-9]\{2\}\)/s//\♥️\2 ⏰\3:\4/;s,\[0\],\🔴,g;s,\[1\]\ ,\🔵,g;s,\[stone\],\ 💪,;s,\[herb\],\ 🌿,;s,\[grass\],\ 🌿,g;s,\[hit\],🗡️,;s,\[2hit\],⚔️,;s,\[rage\],⚰️,;s,\[bot\],🧟‍,;s,\[vs\]\ ,🆚\ 👹,;s,\[rip\],💀,g'
        else
            echo 1 > BREAK_LOOP
            printf '%s%s%s\n' "$BLACK_YELLOW" "$(G_T "Battle is over")." "$COLOR_RESET"
            sleep 2s
        fi

    }

    cf_access

    : > BREAK_LOOP
    echo "$(($(date +%s) - LA))" > last_atk

    until [ -s "BREAK_LOOP" ]; do

        cf_access

        #/attack
        if [ "$(date +%s)" -gt "$(($(cat last_atk) + LA))" ]; then

            (
                w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "${URL}$(cat HITMANA)" -o user_agent="$vUserAgent" > "$TMP/SRC"
            ) > /dev/null 2>&1 &
            time_exit 17

            cf_access
            date +%s > last_atk

        else

            (
                w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "$URL/undying" -o user_agent="$vUserAgent" > "$TMP/SRC"
            ) > /dev/null 2>&1 &
            time_exit 17

            cf_access
            sleep 1s

        fi

    done

    #/end
    unset cf_access
    printf '%s (✔)\n' "$(G_T "Undying")"
    sleep 15s
    apply_event undying

}

undying_start()
{

    cd "$TMP" || return

    case $(date +%H:%M) in
        09:5[5-9] | 15:5[5-9] | 21:5[5-9])
            hpmp -fix
            apply_event undying

            printf '%s...\n%s' "$(G_T "Valley of the Immortals will be started")" "$(date +%Hh:%Mm)"

            hpmp -now

            until [ "$(date +%M)" = "00" ] || [ "$(date +%M)" = "01" ] && [ "$(date +%S)" -gt "10" ]; do
                sleep 4
            done

            (
                w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "$URL/undying/" -o user_agent="$vUserAgent" > "$TMP/SRC"
            ) > /dev/null 2>&1 &
            time_exit 17

            until grep -q -o 'out_gate' "$TMP/SRC"; do
                sleep 4
                (
                    w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "$URL/undying/" -o user_agent="$vUserAgent" > "$TMP/SRC"
                ) > /dev/null 2>&1 &
                time_exit 17
            done

            if grep -q -o -E '/undying/mana/[?][r][=][0-9]+' "$TMP/SRC"; then

                MANA_LINK=$(grep -o -E '/undying/mana/[?][r][=][0-9]+' "$TMP/SRC" | head -n1)

                (
                    w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "${URL}${MANA_LINK}" -o user_agent="$vUserAgent" > "$TMP/SRC"
                ) > /dev/null 2>&1 &
                time_exit 17

                arena_fullmana

                apply_event undying

            fi

            undying_fight
            ;;
    esac

}
