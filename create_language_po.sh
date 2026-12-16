#!/bin/sh
# Script Name: create_language_po.sh
# This script facilitates the creation of language PO files.

# (c) 2019-26 Ueliton Alves Dos Santos
# License: CC BY-NC-SA 4.0

# Check if translate-shell (trans) is installed
if ! command -v trans > /dev/null 2>&1; then
    printf "translate-shell is not installed.\n"
    printf "Install it now? [Y/n]: "
    _answer=$(dd bs=1 count=1 2> /dev/null)
    case "$_answer" in
        n | N)
            printf "Aborted.\n"
            exit 1
            ;;
        *)
            printf "Installing translate-shell...\n"
            if command -v pkg > /dev/null 2>&1; then
                pkg install translate-shell -y
            elif command -v apt > /dev/null 2>&1; then
                apt install translate-shell -y
            elif command -v apk > /dev/null 2>&1; then
                apk add translate-shell
            else
                printf "No package manager found. Install translate-shell manually.\n"
                exit 1
            fi
            ;;
    esac
fi

twm_dir="twm"
cd "$HOME/$twm_dir" || exit 1

if [ -z "$1" ]; then
    printf "Usage: %s <script.sh>\n" "$0"
    exit 1
fi

SCRIPT="$HOME/$twm_dir/${1}"
SOURCE="en" # Source language set to English
# List of target languages for translation.
TARGET="de en es fr hi id it pl pt ro ru sr zh"

# Define the path to the LANGUAGE.csv file.
FILE="$HOME/$twm_dir/LANGUAGE.csv"

# Define the text to be kept in the LANGUAGE.csv file.
TEXT="|de Deutsch|en English|es Español|fr Français|hi hindi|id Indonesian|it Italiano|pl Polski|pt Português|ro Română|ru Русский|sr Srpski|zh 中文|"
SEPARATOR="|----------|----------|----------|-----------|--------|-------------|-----------|---------|------------|---------|----------|---------|-------|"

# Check if the file exists
if [ -f "$FILE" ]; then
    # Check if header and separator exist
    if [ "$(sed -n '1p' "$FILE")" != "$TEXT" ] || [ "$(sed -n '2p' "$FILE")" != "$SEPARATOR" ]; then
        # Prepend header and separator
        printf '%s\n%s\n' "$TEXT" "$SEPARATOR" | cat - "$FILE" > temp && mv temp "$FILE"
    else
        # Update header only
        sed -i "1s/.*/$TEXT/" "$FILE"
    fi
else
    # Create new file with header and separator
    printf '%s\n%s\n' "$TEXT" "$SEPARATOR" > "$FILE"
fi

reset
clear # Clear the terminal screen

ls
if [ -z "$SCRIPT" ]; then
    printf "\nScript name:\n"
    printf "> "
    SCRIPT=$(dd bs=512 count=1 2> /dev/null)
fi

# Check if the script exists
if [ ! -f "$SCRIPT" ]; then
    echo "Error: Script '$SCRIPT' not found!"
    exit 1
fi

# Extrai termos G_T do script
echo "Extraindo termos..."
if ! grep -q -o -E '\$\(G_T ["'"'"']([^"'"'"']*?)["'"'"']\)' "$SCRIPT"; then
    echo "** Erro na estrutura G_T **"
    echo 'Abrindo nano em 10 segundos...'
    sleep 10
    nano -l -Y sh "$SCRIPT"
    wait
    exit 0
fi

# Extrai termos únicos
grep -o -E '\$\(G_T ["'"'"']([^"'"'"']*?)["'"'"']\)' "$SCRIPT" \
    | sed 's/^\$(G_T "//; s/")$//' | sort -u > TERMS_LIST

# Display the extracted terms for v
echo ""
echo "Extracted terms:"
echo "----------------------------------------"
cat -n TERMS_LIST
echo "----------------------------------------"
echo ""

# Count total terms
TOTAL_TERMS=$(wc -l < TERMS_LIST)
CURRENT_TERM=0

echo "Found $TOTAL_TERMS unique terms to translate"
echo "=========================================="

# Process each term using a numbere
if [ -s TERMS_LIST ]; then
    LINE_NUM=1
    while [ $LINE_NUM -le "$TOTAL_TERMS" ]; do
        # Extract the specific line using
        CURRENT_TERM=$(sed -n "${LINE_NUM}p" TERMS_LIST)

        echo ""
        echo "=========================================="
        echo "[$LINE_NUM/$TOTAL_TERMS] Processing term: $CURRENT_TERM"
        echo "=========================================="

        # Check if term already exists in
        if grep -q -F "|$CURRENT_TERM|" "$HOME/$twm_dir/LANGUAGE.csv"; then
            echo "✓ Term already translated!"

            # Get the line number of the mat
            LINE_NUMBER=$(grep -n -F "|$CURRENT_TERM|" "$HOME/$twm_dir/LANGUAGE.csv" | head -n 1 | cut -d: -f1)

            echo "Opening nano at line $LINE_NUMBER for review..."
            echo "Close nano (Ctrl+X) to continue to next term"

            # Open nano at the specific line
            nano -l -S -Y po +"$LINE_NUMBER" "$HOME/$twm_dir/LANGUAGE.csv"
            wait

        else
            echo "→ Translating term..."

            # Translate the term
            TRANSLATION_LINE=""
            for i in $TARGET; do
                if [ "$i" = "$SOURCE" ]; then
                    R="$CURRENT_TERM"
                else
                    # Translate using translate-sh
                    R=$(trans -e bing -b :"$i" "$CURRENT_TERM" 2> /dev/null)
                    # If translation fails, use th
                    if [ -z "$R" ]; then
                        R="$CURRENT_TERM"
                    fi
                fi

                TRANSLATION_LINE="${TRANSLATION_LINE}|${R}"

                # Print the current language be
                case $i in
                    de) printf "  Deutsch: %s\n" "$R" ;;
                    en) printf "  English: %s\n" "$R" ;;
                    es) printf "  Español: %s\n" "$R" ;;
                    fr) printf "  Français: %s\n" "$R" ;;
                    hi) printf "  Hindi: %s\n" "$R" ;;
                    id) printf "  Indonesian: %s\n" "$R" ;;
                    it) printf "  Italiano: %s\n" "$R" ;;
                    pl) printf "  Polski: %s\n" "$R" ;;
                    pt) printf "  Português: %s\n" "$R" ;;
                    ro) printf "  Română: %s\n" "$R" ;;
                    ru) printf "  Русский: %s\n" "$R" ;;
                    sr) printf "  Srpski: %s\n" "$R" ;;
                    zh) printf "  中文: %s\n" "$R" ;;
                esac
            done

            # Add translation to LANGUAGE.csv
            printf '%s\n' "${TRANSLATION_LINE}|" >> "$HOME/$twm_dir/LANGUAGE.csv"

            # Get the line number of the new
            LINE_NUMBER=$(grep -n -F "|$CURRENT_TERM|" "$HOME/$twm_dir/LANGUAGE.csv" | tail -n 1 | cut -d: -f1)

            echo ""
            echo "✓ Translation added at line $LINE_NUMBER"
            echo "Opening nano for review and adjustments..."
            echo "Close nano (Ctrl+X) to continue to next term"

            # Open nano at the newly added l
            #   nano -l -S -Y po +"$LINE_NUMBER" "$HOME/$twm_dir/LANGUAGE.csv"
            #   wait
        fi

        # Remove duplicatas mantendo o cabeçalho e separador
        head -n 2 "$HOME/$twm_dir/LANGUAGE.csv" > TEMP
        tail -n +3 "$HOME/$twm_dir/LANGUAGE.csv" | sort -u >> TEMP
        mv TEMP "$HOME/$twm_dir/LANGUAGE.csv"

        echo ""
        echo "✓ Term $LINE_NUM/$TOTAL_TERMS completed"

        # Automatic pause before next ter
        if [ $LINE_NUM -lt "$TOTAL_TERMS" ]; then
            echo ""
            echo "--- Continuing to next term in 2 seconds ---"
            #   sleep 2
        fi

        LINE_NUM=$((LINE_NUM + 1))
    done
fi

# Clean up temporary files
rm -f TERMS_LIST TEMP TEXT 2> /dev/null

echo ""
echo "=========================================="
echo "✓ All $TOTAL_TERMS terms have been processed!"
echo "=========================================="

# Open the complete file at the end
echo ""
false && {
    echo "Opening complete LANGUAGE.csv file for final review..."
    sleep 2
    nano -l -S -Y po "$HOME/$twm_dir/LANGUAGE.csv"
    wait
}
echo "Done!"
echo ""
ls -S
