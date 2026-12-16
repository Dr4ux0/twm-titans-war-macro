# $HOME/$twm_dir/campaign.sh
# (c) 2019-26 Ueliton Alves
# License: CC BY-NC-SA 4.0

campaign_func()
{
    printf "$(G_T "Campaign...")\n"
    (
        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}/campaign/" -o user_agent="$vUserAgent" > $TMP/SRC
    ) > /dev/null 2>&1 &
    time_exit 20
    if grep -q -o -E '/campaign/(go|fight|attack|end)/[?]r[=][0-9]+' $TMP/SRC; then
        #/'=\\\&apos
        local CAMPAIGN=$(grep -o -E '/campaign/(go|fight|attack|end)/[?]r[=][0-9]+' $TMP/SRC | head -n 1)
        local BREAK=$(($(date +%s) + 60))
        while [ -n "$CAMPAIGN" ] && [ $(date +%s) -lt "$BREAK" ]; do
            case $CAMPAIGN in
                *go* | *fight* | *attack* | *end*)
                    (
                        w3m -cookie -o http_proxy=$PROXY -o accept_encoding=UTF-8 -debug -dump_source "${URL}$CAMPAIGN" -o user_agent="$vUserAgent" > $TMP/SRC
                    ) > /dev/null 2>&1 &
                    time_exit 20
                    echo "$CAMPAIGN"
                    local CAMPAIGN=$(grep -o -E '/campaign/(go|fight|attack|end)/[?]r[=][0-9]+' $TMP/SRC | head -n 1)
                    ;;
            esac
        done
    fi
    printf "%b%s (✔)%b\n" "${GREEN_BLACK}" "$(G_T "Campaign")" "${COLOR_RESET}"
}
