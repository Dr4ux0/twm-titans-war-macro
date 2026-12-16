# $twm_dir/allies.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0
# shellcheck disable=SC2034,SC2059,SC2086,SC2154,SC2164,SC1008

members_allies()
{
    cd $TMP
    : >> allies.txt

    clan_id

    if [ -n "$CLD" ]; then
        printf "%b" "${BLACK_CYAN}\n$(G_T "Updating clan members into allies")${COLOR_RESET}\n\n"

        for num in $(seq 5 -1 1); do
            printf "${PURPLEis_BLACK}/clan/${CLD}//${num}${COLOR_RESET}\n"

            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/clan/${CLD}//${num}" -o user_agent="$vUserAgent" | grep -o '/images/icon/race/.*.png.* alt=.*/>.*, <span' | sed 's#/images/icon/race/#\n/images/icon/race/#g' | sed 's#/images/icon/race/[[:digit:]]\(.*\).png\(.*\)\ alt=\("'"\)\("'"\)/>\(.*\),\ <span#\n\5\n#g' | cut -d'>' -f2 | cut -d',' -f1 | cut -d'<' -f1 | grep . | sed 's,\ ,_,' >> allies.txt
            ) > /dev/null 2>&1 &
            time_exit 17

        done

        sort -u allies.txt -o allies.txt

    fi

    printf "%b" "${BLACK_CYAN}\n$(G_T "Allies for Coliseum and King of the Immortals"):\n${COLOR_RESET}\n"
    cat allies.txt
    printf "%b" "${BLACK_CYAN}$(G_T "Wait to continue").${COLOR_RESET}\n"
    sleep 1
}

id_allies()
{
    printf "%b" "${BLACK_CYAN}$(G_T "Looking for allies on friends list")${COLOR_RESET}\n"
    cd $TMP
    printf "${PURPLEis_BLACK}/mail/friends${COLOR_RESET}\n"

    (
        w3m -cookie -o http_proxy="$PROXY" -o accept_encoding=UTF-8 -dump_source "${URL}/mail/friends" -o user_agent="$vUserAgent" > $TMP/SRC
    ) > /dev/null 2>&1 &
    time_exit 17

    NPG=$(cat $TMP/SRC | grep -o -E '/mail/friends/([[:digit:]]{0,4})[^[:alnum:]]{4}62[^[:alnum:]]{3}62[^[:alnum:]]' | sed 's/\/mail\/friends\/\([[:digit:]]\{0,4\}\).*/\1/')

    : > tmp.txt

    if [ -z "$NPG" ]; then
        printf "${PURPLEis_BLACK}/mail/friends${COLOR_RESET}\n"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/mail/friends" -o user_agent="$vUserAgent" | sed 's,/user/,\n/user/,g' | grep '/user/' | grep '/mail/' | cut -d\< -f1 >> tmp.txt
        ) > /dev/null 2>&1 &
        time_exit 17

    else

        for num in $(seq "$NPG" -1 1); do
            printf "%b" "${BLACK_CYAN}$(G_T "Friends list page") ${num}${COLOR_RESET}\n${PURPLEis_BLACK}/mail/friends/${num}${COLOR_RESET}\n"

            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/mail/friends/${num}" -o user_agent="$vUserAgent" | sed 's,/user/,\n/user/,g' | grep '/user/' | grep '/mail/' | cut -d\< -f1 >> tmp.txt
            ) > /dev/null 2>&1 &
            time_exit 17

        done

    fi

    sort -u tmp.txt -o tmp.txt
    cat tmp.txt | cut -d\> -f2 | sed 's,\ ,_,' > allies.txt
}

clan_allies()
{
    clan_id

    if [ -n "$CLD" ]; then
        cd $TMP
        echo "" > callies.txt
        cat tmp.txt | cut -d/ -f3 > ids.txt
        printf "%b" "${BLACK_CYAN}\n$(G_T "Clan allies by Leader, Deputy on friends list")\n${COLOR_RESET}\n"
        Lnl=$(cat ids.txt | wc -l)
        nl=1
        ts=0

        for num in $(seq "$Lnl" -1 "$nl"); do
            IDN=$(cat ids.txt | tail -n $Lnl | head -n 1)

            if [ -n "$IDN" ]; then
                printf "${Lnl} ${PURPLEis_BLACK}/user/${IDN}${COLOR_RESET}\n"

                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -dump_source "${URL}/user/${IDN}" -o user_agent="$vUserAgent" > $TMP/SRC
                ) > /dev/null 2>&1 &
                time_exit 17

                LEADPU=$(cat $TMP/SRC | sed 's,/clan/,\n/clan/,g' | grep -E "</a>, <span class='blue'|</a>, <span class='green'" | cut -d\< -f1 | cut -d\> -f2)
                alCLAN=$(cat $TMP/SRC | grep -E -o '/clan/[0-9]{1,3}' | tail -n1)
                printf "${PURPLEi_BLACK} ${LEADPU} - ${alCLAN}${COLOR_RESET}\n"

                if [ -n "$LEADPU" ]; then
                    ts=$((ts + 1))
                    echo $LEADPU | sed 's,\ ,_,' >> callies.txt
                    printf "%b" "${BLACK_CYAN} ${ts}. $(G_T "Ally") ${LEADPU} ${alCLAN} $(G_T "added").${COLOR_RESET}\n"
                    sort -u callies.txt -o callies.txt
                fi

                Lnl=$((Lnl - 1))

            fi

            sleep 0.5s

        done

    fi
}

conf_allies()
{
    cd $TMP
    clear
    printf "%b" "${BLACK_CYAN}\n$(G_T "The script will consider users on your friends list and Clan as allies").\n$(G_T "Leader, Deputy on friend list will add Clan allies").\n${COLOR_RESET}\n1) $(G_T "Add, update alliances (All Battles)")\n\n2) $(G_T "Add, update just Herois alliances (Coliseum, King of immortals)")\n\n3) $(G_T "Add update just Clan alliances (Altars, Clan Coliseum and Clan Fight)")\n\n4) $(G_T "Do nothing")\n"

    if [ -f "$twm_conf/al_file" ] && [ -s "$twm_conf/al_file" ]; then
        AL=$(cat "$twm_conf"/al_file)
    else
        while true; do
            printf "Set up alliances[1 to 4]: "
            AL=""
            while true; do
                char=$(dd bs=1 count=1 2> /dev/null)
                if [ "$char" = "$(printf '\n')" ] || [ "$char" = "$(printf '\r')" ] || [ -z "$char" ]; then
                    break
                fi
                AL="${AL}${char}"
            done
            al_opt=$(printf "%s" "$AL" | tr '[:upper:]' '[:lower:]')
            if [ "$AL" = "1" ] || [ "$AL" = "2" ] || [ "$AL" = "3" ] || [ "$AL" = "4" ]; then
                break
            elif printf "%s" "$al_opt" | grep -qE '^[cCaAरद्दMmомОoOo取xX]$'; then
                AL=4
                break
            fi
            printf "Invalid option: %s\n" "$AL"
        done
    fi

    case $AL in
        1)
            id_allies
            clan_allies
            members_allies
            ALD=1
            echo "1" > "$twm_conf"/al_file
            printf "%b" "$(G_T "Alliances on all battles active")\n"
            ;;
        2)
            id_allies
            members_allies

            if [ -e "$TMP/callies.txt" ]; then
                : > "$TMP"/callies.txt
            fi

            ALD=1
            echo "2" > "$twm_conf"/al_file
            printf "%b" "$(G_T "Just Herois alliances now").\n"
            ;;
        3)
            id_allies
            clan_allies

            if [ -e "$TMP/allies.txt" ]; then
                : > "$TMP"/allies.txt
            fi

            unset ALD
            echo "3" > "$twm_conf"/al_file
            printf "%b" "$(G_T "Just Clan alliances now").\n"
            ;;
        4)
            printf "%b" "$(G_T "Nothing changed").\n"
            ALD=1
            echo "4" > "$twm_conf"/al_file
            : >> "$TMP"/allies.txt
            : >> "$TMP"/callies.txt
            ;;
        *)
            clear

            if [ -n "$AL" ]; then
                printf "\n Invalid option: %s\n" "$AL"
                kill -9 $$ 2> /dev/null
            else
                printf "\n Time exceeded!\n"
            fi

            ;;
    esac
}
