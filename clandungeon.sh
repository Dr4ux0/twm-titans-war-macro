# $HOME/$twm_dir/clandungeon.sh
# (c) 2019-26 Ueliton Alves
# License: CC BY-NC-SA 4.0

clanDungeon()
{
    clan_id
    if [ -n "$CLD" ]; then
        printf "$(G_T "Checking Clan Dungeon")...\n"
        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/clandungeon/?close" -o user_agent="$vUserAgent" > $TMP/SRC
        ) > /dev/null 2>&1 &
        time_exit 17
        local CLANDUNGEON=$(grep -o -E '/clandungeon/(attack/[?][r][=][0-9]+|[?]close)' $TMP/SRC | head -n 1)
        local BREAK=$(($(date +%s) + 60))
        until [ -z "$CLANDUNGEON" ] || [ $(date +%s) -ge "$BREAK" ]; do
            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}${CLANDUNGEON}" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 17
            echo " ⚔ $CLANDUNGEON"
            local CLANDUNGEON=$(grep -o -E '/clandungeon/(attack/[?][r][=][0-9]+|[?]close)' $TMP/SRC | head -n 1)
        done
        printf "${GREEN_BLACK}$(G_T "Clan Dungeon") (✔)${COLOR_RESET}\n"
    fi
}
