# $twm_dir/loginlogoff.sh
# (c) 2019-26
# Ueliton Alves Dos Santos
# CC BY-NC-SA 4.0

# Function to convert string to
to_octal()
{
    printf '%s' "$1" | od -An -to1 | tr -d '\n' | sed 's/ /\\/g'
}

login_logoff()
{
    : "${vUserAgent:=Mozilla/5.0}"
    if [ -f "$TMP/cript_file" ]; then
        # Octal Decoding after Base
        printf "%b" "$(base64 -d "$TMP/cript_file")" > "$TMP/cookie_file"
        chmod 600 "$TMP/cookie_file"
        w3m -cookie -o "http_proxy=$PROXY" -post "$TMP/cookie_file" -dump "$URL/?sign_in=1" -o "user_agent=$vUserAgent" > /dev/null 2>&1
        printf "%s\n" "$(G_T "Setting session cookie")..."
        w3m -cookie -o "http_proxy=$PROXY" -post "$TMP/cookie_file" -dump "$URL/?sign_in=1" -o "user_agent=$vUserAgent" > /dev/null 2>&1
        printf "%s.\n" "$(G_T "Session configured")"
        rm "$TMP/cookie_file" > /dev/null 2>&1
    fi
    w3m -cookie -o "http_proxy=$PROXY" -dump "$URL/user" -o "user_agent=$vUserAgent" | grep "\[level" | grep -o -E "[[:space:]][[:upper:]][[:lower:]]{0,15}[[:space:]]{0,1}[[:upper:]]{0,1}[[:lower:]]{0,14}[[:space:]]" > "$TMP/acc_file"
    printf "%s\n" "$(G_T "Checking if user matches")..."
    sed -i 's/^[ \t]*//;s/[ \t]*$//' "$TMP/acc_file"
    #---
    ACC=$(dd if="$TMP/acc_file" 2> /dev/null)
    if [ -n "$ACC" ] && [ -n "$URL" ]; then
        clear
        printf "%s\n" "$(G_T "Please wait")..."
        printf "[%s %s... (5s) - ENTER %s] \n" "$(G_T "Wait to")" "$ACC" "$(G_T "to other account")"
        # Timeout with countdown
        (sleep 5s > /dev/null 2>&1 && pkill -SIGTERM -s 0 dd > /dev/null 2>&1) > /dev/null 2>&1 &
        dd bs=512 count=1 > /dev/null 2>&1
        result=$?
        if [ "$result" -ne 0 ]; then
            # timeout - continue countdown
            unset FIXHP FIXMP STATUS NOWHP MPPER
        else
            # user input - abort
            pkill -SIGTERM -s 0 sleep > /dev/null 2>&1
            ACC=
        fi
        pkill -SIGTERM -s 0 dd > /dev/null 2>&1
        unset FIXHP FIXMP STATUS NOWHP NOWMP HPPER MPPER
    fi
    #---
    clear
    printf "%s\n" "$(G_T "Please wait")..."
    while [ -z "$ACC" ] && [ -n "$URL" ]; do
        log_in()
        {
            w3m -cookie -o "http_proxy=$PROXY" -dump "$URL/?exit" -o "user_agent=$vUserAgent" > /dev/null 2>&1
            printf "%b%s%b\n" "$BLACK_YELLOW" "$(G_T "In case of error will repeat")" "$COLOR_RESET"
            printf "%s " "$(G_T "Username"):"
            username=
            while true; do
                char=$(dd bs=1 count=1 2> /dev/null)
                if [ "$char" = "$(printf '\n')" ] || [ "$char" = "$(printf '\r')" ] || [ -z "$char" ]; then
                    break
                fi
                username="${username}${char}"
            done
            printf "%s " "$(G_T "Password"):"
            # Invisible password method based on senha.sh (byte-by-byte reading)
            COR_INVISIVEL="\033[30;40m"
            RESET="\033[0m"
            printf '%b' "$COR_INVISIVEL"
            password=""
            while true; do
                char=$(dd bs=1 count=1 2> /dev/null)
                if [ "$char" = "$(printf '\n')" ] || [ "$char" = "$(printf '\r')" ] || [ "$char" = "" ]; then
                    break
                fi
                password="${password}${char}"
            done
            printf '%b' "$RESET"
            printf "\n"

            printf "  %s\n" "$(G_T "Please wait")..."

            #/cryptography com representação Octal
            if [ -z "$ACC" ]; then
                to_octal "login=$username&pass=$password" | base64 -w 0 > "$TMP/cript_file"
                chmod 600 "$TMP/cript_file"
                printf "%b" "$(base64 -d "$TMP/cript_file")" > "$TMP/cookie_file"
                chmod 600 "$TMP/cookie_file"
            else
                printf "%b" "$(base64 -d "$TMP/cript_file")" > "$TMP/cookie_file"
                chmod 600 "$TMP/cookie_file"
            fi

            #/login2x
            unset username password
            w3m -cookie -o "http_proxy=$PROXY" -post "$TMP/cookie_file" -dump "$URL/?sign_in=1" -o "user_agent=$vUserAgent" > /dev/null 2>&1
            printf "%s\n" "$(G_T "Setting session cookie")..."
            w3m -cookie -o "http_proxy=$PROXY" -post "$TMP/cookie_file" -dump "$URL/?sign_in=1" -o "user_agent=$vUserAgent" > /dev/null 2>&1
            printf "%s.\n" "$(G_T "Session configured")"
            rm "$TMP/cookie_file" > /dev/null 2>&1
        }
        log_in
        clear
        printf "%s\n" "$(G_T "Please wait")..."
        w3m -cookie -o "http_proxy=$PROXY" "$URL/user" -o "user_agent=$vUserAgent" | grep "\[level" | grep -o -E "[[:space:]][[:upper:]][[:lower:]]{0,15}[[:space:]]{0,1}[[:upper:]]{0,1}[[:lower:]]{0,14}[[:space:]]" > "$TMP/acc_file"
        printf "%s\n" "$(G_T "Checking if user matches")..."
        ACC=$(dd if="$TMP/acc_file" 2> /dev/null)
        if [ -n "$ACC" ]; then
            break
        fi
    done
    messages_info
}
