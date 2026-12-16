# $twm_dir/coliseum.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0
# shellcheck shell=sh
# shellcheck disable=SC2086,SC2046,SC2154,SC2059,SC2070,SC2003,SC2155,SC3043,SC2164

coliseum_fight()
{

    if [ -d "/dev/shm" ]; then
        local dir_ram="/dev/shm/"

    else
        local dir_ram="$PREFIX/tmp/"

    fi

    mkdir -p $dir_ram
    local src_ram=$(mktemp -p $dir_ram data.XXXXXX)
    local full_ram=$(mktemp -p $dir_ram data.XXXXXX)
    local tmp_ram=$(mktemp -d -t twmdir.XXXXXX)
    cp -r $TMP/* $tmp_ram
    cd $tmp_ram

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/train" -o user_agent="$vUserAgent" | grep -o -E '\(([0-9]+)\)' | sed 's/[()]//g' > $full_ram
    ) &
    time_exit 20

    #/enterFight
    local LA=4    #2.Interval attack
    local HPER=38 #3.HPER % to heal
    local RPER=5  #4.RPER % to random
    printf "\n$(G_T "Coliseum") ...\n"

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug $URL/settings/graphics/0 -o user_agent="$vUserAgent" > $src_ram
    ) > /dev/null 2>&1 &
    time_exit 17

    printf "/settings/graphics/0\n"

    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/coliseum" -o user_agent="$vUserAgent" > $src_ram
    ) > /dev/null 2>&1 &
    time_exit 17

    if grep -q -o '?end_fight' $src_ram; then

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug "$URL/coliseum/?end_fight=true" -o user_agent="$vUserAgent" | head -n 11 | tail -n 7 | sed "/\[2hit/d;/\[str/d;/combat/d"
        ) > /dev/null 2>&1 &
        time_exit 17

        printf "/coliseum/?end_fight=true\n"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "$URL/coliseum" -o user_agent="$vUserAgent" > $src_ram
        ) > /dev/null 2>&1 &
        time_exit 17

    fi

    local access_link=$(grep -o -E '/coliseum(/[A-Za-z]+/[?]r[=][0-9]+|/)' $src_ram | sed -n '1p')
    local go_stop=$(grep -o -E '/coliseum/enterFight/[?]r[=][0-9]+' $src_ram)

    if [ -n "$go_stop" ]; then
        printf " 👣 $(G_T "Entering")...\n${go_stop}\n"

        (
            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}${go_stop}" -o user_agent="$vUserAgent" > $src_ram
        ) > /dev/null 2>&1 &
        time_exit 17

        local access_link=$(grep -o -E '/coliseum(/[A-Za-z]+/[?]r[=][0-9]+|/)' $src_ram | grep -v 'dodge' | sed -n 1p)
        #/wait
        printf " 😴 $(G_T "Waiting")...\n"
        local first_time=$(date +%s) #6

        until grep -q -o 'coliseum/dodge/' $src_ram || [ $(date +%s) -gt $(expr $first_time + 30) ]; do

            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$access_link" -o user_agent="$vUserAgent" > $src_ram
            ) > /dev/null 2>&1 &
            time_exit 17

            local access_link=$(grep -o -E '/(coliseum/[A-Za-z]+/[?]r[=][0-9]+|coliseum)' $src_ram | grep -v 'dodge' | sed -n 1p) #5
            printf " 💤	...\n${access_link}\n"
            sleep 3s

        done

        cl_access()
        {
            [ -n "$BREAK_LOOP" ] && return
            last_heal=$(($(date +%s) - 90))                                                                                                                       #8.last_heal
            last_dodge=$(($(date +%s) - 20))                                                                                                                      #9.last_dodge
            last_atk=$(($(date +%s) - LA))                                                                                                                        #10.last_atk
            USH=$(grep -o -E '(hp)[^A-z0-9]{1,4}[0-9]{2,5}' $src_ram | grep -o -E '[0-9]{2,5}' | sed 's,\ ,,g')                                                   #11.USH
            ENH=$(grep -o -E '(nbsp)[^A-Za-z0-9]{1,2}[0-9]{1,6}' $src_ram | sed -n 's,nbsp[;],,;s,\ ,,;1p')                                                       #12.ENH
            USER=$(grep -o -E '([[:upper:]][[:lower:]]{0,15}( [[:upper:]][[:lower:]]{0,13})?)[[:space:]][^[:alnum:]]s' $src_ram | sed -n 's,\ [<]s,,;s,\ ,_,;2p') #13.USER
            ATK=$(grep -o -E '/coliseum/atk/[?]r[=][0-9]+' $src_ram | sed -n 1p)                                                                                  #14.ATK
            ATKRND=$(grep -o -E '/coliseum/atkrnd/[?]r[=][0-9]+' $src_ram)                                                                                        #15.ATKRND
            DODGE=$(grep -o -E '/coliseum/dodge/[?]r[=][0-9]+' $src_ram)                                                                                          #16.DODGE
            HEAL=$(grep -o -E '/coliseum/heal/[?]r[=][0-9]+' $src_ram)                                                                                            #17.HEAL
            if [ -n "$USH" ]; then
                RHP=$(expr $USH '*' $RPER / 100 + $USH | cut -d. -f1)
            else
                RHP=0
            fi
            if [ -s "$full_ram" ]; then
                HLHP=$(expr $(cat $full_ram) '*' $HPER / 100 | cut -d. -f1)
            else
                HLHP=0
            fi

            if grep -q -o '/dodge/' $src_ram; then # Exibe batalha se houver link de esquiva...
                printf "\n     🙇‍ "
                w3m -dump -T text/html "$src_ram" | head -n 18 | sed '0,/^\([a-z]\{2\}\)[[:space:]]\([0-9]\{2,5\}\)\([0-9]\{2\}\):\([0-9]\{2\}\)/s//\♥️\2 ⏰\3:\4/;s,\[0\]\ ,\🔴,g;s,\[1\]\ ,\🔵,g;s,\[stone\],\ 💪,;s,\[herb\],\ 🌿,;s,\[grass\],\ 🌿,g;s,\[potio\],\ 💊,;s,\ \[health\]\ ,\ 🧡,;s,\ \[icon\]\ ,\ 🐾,g;s,\[rip\],\ 💀,g'

            else #...exibiu || aguarda ou finaliza...

                if grep -q -o '?end_fight=true' $src_ram; then # aguarda como expectador...

                    if [ $(date +%s) -gt $(expr $first_time + 300) ]; then # se passar 300s...

                        (
                            w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/coliseum" -o user_agent="$vUserAgent" > $src_ram
                        ) > /dev/null 2>&1 &
                        time_exit 17

                        printf "\n     🙇‍ "
                        w3m -dump -T text/html "$src_ram" | head -n 18 | sed '0,/^\([a-z]\{2\}\)[[:space:]]\([0-9]\{2,5\}\)\([0-9]\{2\}\):\([0-9]\{2\}\)/s//\♥️\2 ⏰\3:\4/;s,\[0\]\ ,\🔴,g;s,\[1\]\ ,\🔵,g;s,\[stone\],\ 💪,;s,\[herb\],\ 🌿,;s,\[grass\],\ 🌿,g;s,\[potio\],\ 💊,;s,\ \[health\]\ ,\ 🧡,;s,\ \[icon\]\ ,\ 🐾,g;s,\[rip\],\ 💀,g'
                        #      time_exit 17
                    fi #...passou 300s
                else   #...cessa espera || finaliza...

                    BREAK_LOOP=1
                    printf "${BLACK_YELLOW}$(G_T "Battle is over").${COLOR_RESET}\n"
                    sleep 2s
                    return
                fi #...finalizou a batalha
            fi     #...cessou procura por esquiva
        }          #...fecha a função

        cl_access
        local OLDHP=$USH #18.OLDHP
        BREAK_LOOP=""
        local first_time=$(date +%s) #7.last_time

        until [ -n "$BREAK_LOOP" ]; do

            #/heal
            if [ "$USH" -lt "$HLHP" ] && [ $(date +%s) -gt $(expr $last_heal + 90) ] && [ $(date +%s) -lt $(expr $last_heal + 300) ]; then

                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$HEAL" -o user_agent="$vUserAgent" > $src_ram
                ) > /dev/null 2>&1 &
                time_exit 17

                cl_access
                echo "$USH" > $full_ram #1.FULL
                #    OLDHP=$USH
                last_heal=$(date +%s) #8.last_heal
                last_atk=$(date +%s)  #11.last_atk

            #/dodge
            elif ! grep -q -o 'txt smpl grey' $src_ram && [ $(date +%s) -gt $(expr $last_dodge + 20) ] && [ $(date +%s) -lt $(expr $last_dodge + 300) ] && [ "$USH" -lt "$OLDHP" ]; then

                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$DODGE" -o user_agent="$vUserAgent" > $src_ram
                ) > /dev/null 2>&1 &
                time_exit 17

                cl_access
                OLDHP=$USH             #18.OLDHP
                last_dodge=$(date +%s) #9.last_dodge
                last_atk=$(date +%s)   #11.last_atk

            #/random
            elif [ $(date +%s) -eq $(expr $last_atk + $LA) ] && ! grep -q -o 'txt smpl grey' $src_ram && [ "$RHP" -ge "$ENH" ] || [ $(date +%s) -eq $(expr $last_atk + $LA) ] && ! grep -q -o 'txt smpl grey' $src_ram && grep -q -o "$USER" $tmp_ram/allies.txt; then

                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$ATKRND" -o user_agent="$vUserAgent" > $src_ram
                ) > /dev/null 2>&1 &
                time_exit 17

                cl_access
                last_atk=$(date +%s) #11.last_atk

            #/attack
            elif [ $(date +%s) -gt $(expr $last_atk + $LA) ]; then

                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$ATK" -o user_agent="$vUserAgent" > $src_ram
                ) > /dev/null 2>&1 &
                time_exit 17

                cl_access
                last_atk=$(date +%s) #11.last_atk

            else

                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/coliseum" -o user_agent="$vUserAgent" > $src_ram
                ) > /dev/null 2>&1 &
                time_exit 17

                cl_access
                sleep 1s

            fi

        done

        rm $src_ram $full_ram
        unset last_heal last_dodge last_atk USH ENH USER ATK ATKRND DODGE HEAL BREAK_LOOP cl_access
        #/end
        func_unset

        # if < --- > fi
        if [ "$RUN" != "-cl" ]; then printf "\nYou can run ./twmu -cl\n"; fi

        printf "${GREEN_BLACK}$(G_T "Coliseum") (✔)${COLOR_RESET}\n"

    else
        printf "${WHITEb_BLACK}$(G_T "It was not possible to start the battle at this moment").${COLOR_RESET}\n"

    fi

}

coliseum_start()
{

    local current_time=$(date +%H:%M)
    case "$current_time" in
        09:2[4-9] | 9:5[4-9] | 10:1[0-4] | 10:2[4-9] | 10:5[4-9] | 12:2[4-9] | 13:5[4-9] | 14:5[4-9] | 15:5[4-9] | 16:1[0-4] | 16:2[4-9] | 18:5[4-9] | 20:5[4-9] | 21:2[4-9] | 21:5[4-9] | 22:2[4-9])
            printf "$(G_T "Battle or event time")...\n" && sleep 5s
            return 1
            ;;
    esac

    case "$RUN" in
        *-boot*)

            (
                w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/quest/" -o user_agent="$vUserAgent" > $TMP/SRC
            ) > /dev/null 2>&1 &
            time_exit 20

            while grep -q -o -E '/coliseum/[?]quest_t[=]quest&quest_id[=]11&qz[=][a-z0-9]+' $TMP/SRC; do
                coliseum_fight

                (
                    w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/quest/" -o user_agent="$vUserAgent" > $TMP/SRC
                ) > /dev/null 2>&1 &
                time_exit 20

                local ENDQUEST=$(grep -o -E '/quest/end/11[?]r[=][A_z0-9]+' $TMP/SRC)

                if [ ! -z $ENDQUEST ]; then

                    (
                        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}${ENDQUEST}" -o user_agent="$vUserAgent" > $TMP/SRC
                    ) > /dev/null 2>&1 &
                    time_exit 20

                fi

            done
            ;;
        *-cl*)
            coliseum_fight
            ;;
    esac
}
