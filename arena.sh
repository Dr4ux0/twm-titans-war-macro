# $HOME/$twm_dir/arena.sh
# (c) 2019-26 Ueliton Alves Dos Santos
# License: CC BY-NC-SA 4.0

#/arena
#http://furiadetitas.net/marathon/take/?r=41422587

arena_fault()
{

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "$URL/fault" -o user_agent="$vUserAgent" > $TMP/SRC
    ) > /dev/null 2>&1 &
    time_exit 17

    local BREAK=$(($(date +%s) + 10))

    while grep -q -o '/fault/attack' $TMP/SRC || [ $(date +%s) -lt "$BREAK" ]; do
        local ACCESS=$(grep -o -E '(/fault/attack/[^A-Za-z0-9]r[^A-Za-z0-9][0-9]+)' $TMP/SRC | sed -n '1p')

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "$URL$ACCESS" -o user_agent="$vUserAgent" > $TMP/SRC
        ) > /dev/null 2>&1 &
        time_exit 17

        echo $ACCESS
        sleep 1s

    done
    printf "%s (✔) \n" "$(G_T "fault")"
}

arena_collFight()
{

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "$URL/collfight/enterFight" -o user_agent="$vUserAgent" > $TMP/SRC
    ) > /dev/null 2>&1 &
    time_exit 17

    if grep -q -o '/collfight/' $TMP/SRC; then
        echo "$(G_T "collfight")..."
        echo "/collfight/enterFight"
        local ACCESS=$(sed 's/href=/\n/g' $TMP/SRC | grep 'collfight/take' | head -n1 | cut -d\' -f2)

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "$URL$ACCESS" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "$ACCESS"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "$URL/collfight/enterFight" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "/collfight/enterFight"
        printf "%s (✔) \n" "$(G_T "collfight")"
    fi
}

arena_takeHelp()
{
    clan_id

    if [ -n "$CLD" ]; then

        #  (
        # w3m -cookie -o http_proxy=$PROX
        #  ) >/dev/null 2>&1 &
        #  time_exit 17

        #  echo "/clan/$CLD/quest/take/3"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/clan/$CLD/quest/help/3" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "/clan/$CLD/quest/help/3"

        #  (
        # w3m -cookie -o http_proxy=$PROX
        #  ) >/dev/null 2>&1 &
        #  time_exit 17

        #  echo "/clan/$CLD/quest/take/4"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/clan/$CLD/quest/help/4" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "/clan/$CLD/quest/help/4"

    else

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/settings/claninvite/1" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

    fi
}

arena_deleteEnd()
{
    clan_id

    if [ -n "$CLD" ]; then

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/clan/$CLD/quest/deleteHelp/3" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "/clan/$CLD/quest/deleteHelp/3"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/clan/$CLD/quest/end/3" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "/clan/$CLD/quest/end/3"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/clan/$CLD/quest/deleteHelp/4" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "/clan/$CLD/quest/deleteHelp/4"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/clan/$CLD/quest/end/4" -o user_agent="$vUserAgent" | tail -n0
        ) > /dev/null 2>&1 &
        time_exit 17

        echo "/clan/$CLD/quest/end/4"

    else

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "$URL/clanrating/wantedToClan" -o user_agent="$vUserAgent" | tail -n 0
        ) > /dev/null 2>&1 &
        time_exit 17

    fi
}

arena_duel()
{
    # arena_collFight
    # arena_fault
    # clear
    printf "$(G_T "arena")...\n"
    arena_takeHelp

    (
        w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "${URL}/arena/" -o user_agent="$vUserAgent" > $TMP/SRC
    ) > /dev/null 2>&1 &
    time_exit 17

    local BREAK=$(($(date +%s) + 60))

    until grep -q -o 'lab/wizard' $TMP/SRC || [ $(date +%s) -gt "$BREAK" ]; do

        local ACCESS=$(grep -o -E '(/arena/attack/1/[?]r[=][0-9]+)' $TMP/SRC | sed -n '1p') #/arena/attack/1/1234567*/

        (
            w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "${URL}${ACCESS}" -o user_agent="$vUserAgent" > $TMP/SRC
        ) > /dev/null 2>&1 &
        time_exit 17

        echo " ⚔ ${ACCESS}"
        sleep 1s
    done

    arena_deleteEnd
    printf "%b%s (✔)%b \n" "${GREEN_BLACK}" "$(G_T "arena")" "${COLOR_RESET}"
}

arena_fullmana()
{
    echo "$(G_T "energy arena")...\n"

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source ${URL}/arena/quit -o user_agent="$vUserAgent" | sed "s/href='/\n/g" | grep 'attack/1' | head -n1 | cut -d/ -f5 | tr -cd "[[:digit:]]" > ARENA
    ) > /dev/null 2>&1 &
    time_exit 17

    echo " ⚔ - $(G_T "1 Attack")..."

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/arena/attack/1/?r=$(dd if=ARENA 2> /dev/null)" -o user_agent="$vUserAgent" | sed "s/href='/\n/g" | grep 'arena/lastPlayer' | head -n1 | cut -d\' -f1 | tr -cd "[[:digit:]]" > ATK1
    ) > /dev/null 2>&1 &
    time_exit 17

    echo " ⚔ - $(G_T "Full Attack")..."

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump "${URL}/arena/lastPlayer/?r=$(dd if=ATK1 2> /dev/null)&fullmana=true" -o user_agent="$vUserAgent" | head -n5 | tail -n4
    ) > /dev/null 2>&1 &
    time_exit 17

    printf "%b%s (✔)%b \n" "${GREEN_BLACK}" "$(G_T "energy arena")" "${COLOR_RESET}"
}
