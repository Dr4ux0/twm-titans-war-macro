# AGENTS.md

## Testing

```sh
./evaltest.sh <scriptname>
```
Validates scripts by evaluating them directly (strips comments first).

**Skip eval:** Scripts containing `git fetch`, `git merge`, `git commit`, or `git push` are automatically skipped (only shfmt + shellcheck run).

## Code Formatting

```sh
shfmt -w -s -p -i 4 -ci -fn -sr -bn .
```

## Shellcheck Warnings

When editing scripts, try to resolve shellcheck warnings where possible without breaking functionality.
- Use proper quoting (`"$var"` instead of `$var`)
- Prefer `$(())` for arithmetic (better performance, resolves Shellcheck warnings); `expr` is an optional and valid POSIX-compliant alternative
- Add `cd ... || return` for safety
- Fix `printf` format string issues

**MANDATORY: Shellcheck with BusyBox mode**
Run shellcheck with: `shellcheck -s busybox script.sh`

Critical requirements:
- Double quotes mandatory on variables: `"$var"`
- Directory change handling: `cd ... || return` or `cd ... || exit`

**Prohibition of Variable Expansion in printf Format Strings**
It is strictly prohibited to include variables directly in the first argument (control string) of the `printf` command. This practice avoids security vulnerabilities if the variable contains special characters (like `%`) and ensures compatibility with Shellcheck (SC2059).

- **Use of `%s`**: Should be used for displaying literal text and common strings.
- **Use of `%b` for Colors**: For variables containing **ANSI color codes** or escape sequences (as defined in `colors()`), the use of **`%b`** specifier is mandatory, which correctly interprets backslashes and escapes.

**Practical Examples:**
- **Incorrect:** `printf "${GREEN_BLACK} Success message ${COLOR_RESET}\n"`
- **Correct (Text with Colors):** `printf "%b%s%b\n" "$GREEN_BLACK" "Success message" "$COLOR_RESET"`
- **Correct (Error Warning):** `printf '\e[1;31m%s\e[m\n' "$*"`

For warnings that cannot be resolved without breaking functionality, add `# shellcheck disable=...` directive.

**IMPORTANT:** Scripts must pass `evaltest.sh` and `shfmt` formatting rules.

## Important: Preserve Header Comments

NEVER remove or modify header comments in scripts:
- `# shellcheck disable=...` directives
- Author: `# (c) YYYY Author Name`
- License: `# CC BY-NC-SA 4.0`
- Description comments

These are required for linting, copyright, and licensing.

## Shell Compatibility

- Use `/bin/sh` shebang, not bash
- No bash-specific syntax (use POSIX sh)
- No nested functions (define functions at top level)
- Replace `awk` with `expr`, `cut`, `sed`, `[ ]`
- Replace `[[ ... ]]` with `[ ... ]` (test command)
- Use arithmetic expansion `$(())` instead of `let` or `(( ))`
- Function syntax: use `name() { ... }` instead of `function name()`

### Correct patterns

```sh
# Calculations
RHP=$(expr $(cat HP) '*' $RPER / 100 + $(cat HP) | cut -d. -f1)

# Time comparisons
[ $(date +%s) -gt $(expr $(cat last_heal) + 90) ]

# DO NOT use: `expr \`cat FILE\`` (nested backticks cause errors!)

# Printf with colors (correct way)
RED='\e[1;31m'
NC='\e[0m'
printf "%b%s%b\n" "$RED" "Error message" "$NC"
```

## Key Commands

```sh
./play.sh              # Normal mode
./play.sh -cv          # Cave mode
./play.sh -cl          # Coliseum priority mode
```

## File Structure

- Entry: `play.sh` dispatches to scenario scripts
- Scenarios: `arena.sh`, `cave.sh`, `coliseum.sh`, `king.sh`, `clanfight.sh`, `undying.sh`, `altars.sh`, etc.
- Twm2 has HTML battle logging (action_*.html in battle log dir)

## Architecture Notes

- Main entry: `twm.sh` loads all modules via `eval` on sed-stripped scripts
- Module loading order defined in `twm.sh:19` (loginlogoff, online, flagfight, etc.)
- Config stored in `~/.ueliton/twm/` (lang_file, al_file, ur_file, runmode_file)
- Supports proxy via `func_proxy` in `twm.sh`
- Uses `w3m` for HTTP requests with cookie and proxy support

### Dynamic Path Derivation
The system MUST NOT use hardcoded paths. The `twm_conf` configuration variable must be derived dynamically:
```sh
twm_conf=$(dirname "$(realpath "$0")" | sed 's#/[^/]*$#/.ueliton/twm#')
```

### Module Loading via eval
Loading MUST occur via eval. Before execution, scripts must be processed by `sed '/^#/d; s/ #.*//'` to remove comments and unnecessary spaces, reducing interpretation time.

### Strict Module Loading Order
The sequence defined in twm.sh:19 must be maintained to avoid dependency flaws:
1. loginlogoff.sh
2. online.sh
3. flagfight.sh
4. clanid.sh
5. crono.sh
6. arena.sh
7. coliseum.sh
8. campaign.sh
9. run.sh
10. altars.sh
11. clanfight.sh
12. clancoliseum.sh
13. king.sh
14. undying.sh
15. clandungeon.sh
16. trade.sh
17. career.sh
18. cave.sh
19. allies.sh
20. svproxy.sh
21. check.sh

## Dispatch (Dispatcher)

The script `play.sh` manages execution modes via flags:
- `-cl`: Coliseum priority
- `-cv`: Cave mode
- `-boot` (default): Full system initialization

## Data Persistence

### Configuration Directory
Located at `~/.ueliton/twm/`.

### State Files
- `lang_file` (language)
- `al_file` (alliances)
- `ur_file` (server/region)
- `runmode_file` (execution mode)

### Temporary Log Management
Battle logs in HTML (action_*.html) should be stored in directories based on system volatility. The system MUST check for `/dev/shm` (Linux Shared Memory) and, if absent, use `$PREFIX/tmp/` (Termux).

## Dependency Management

The TWM engine uses an optimized technology stack for terminals:

### HTTP Engine
The `w3m` utility is the primary engine for network operations, supporting cookies, custom User-Agent headers, and dynamic proxies via `func_proxy`.

### Environment Detection and Dependencies
Installation scripts (like `easyinstall.sh`) MUST detect the environment before executing package managers:
- Use `apk` on Alpine/iSH/UserLAnd systems
- Use `apt` on Debian/Ubuntu/WSL systems

### Minimum Dependencies
- `curl` or `w3m`
- `procps` (`ps ax`)
- `coreutils`
- `ncurses-term`

## Licensing Terms

This software is governed by the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License (CC BY-NC-SA 4.0).

1. **Attribution**: Mandatory credit to Ueliton Alves Dos Santos
2. **Non-Commercial Use**: Strictly prohibited any commercial exploitation of this code
3. **ShareAlike**: Any derivative work must be distributed under the same license terms

## Common Pitfalls (Avoid These Errors)

Based on real-world POSIX compliance fixes in apt-cyg and other TWM scripts:

### 1. Never Use `read` in Any Context
**BAD:** `while read -r line; do ... done < file`
**GOOD:** `set -- $(cat file)` then `while [ $# -gt 0 ]; do ...; shift; done`

The SPEC strictly prohibits `read` in **any hypothesis** (em nenhuma hipótese). This includes:
- Parsing loops
- Reading stdin
- Processing file contents

Use `set --` with positional parameters and `shift` instead.

### 2. Never Use Variables in printf Format Strings
**BAD:** `printf "${RED}Message${NC}\n"` or `printf "$usage"`
**GOOD:** `printf "%b%s%b\n" "$RED" "Message" "$NC"` or `printf "%s" "$usage"`

Even if the variable "seems safe", this violates SC2059 and creates security risks.

### 3. No `awk` for Parsing
**BAD:** `awk '{print $1}' file`
**GOOD:** `sed 's/pattern//' file | cut -d' ' -f1`

Use combinations of `sed`, `cut`, and `grep` for POSIX compliance.

### 4. No `local` Variables
**BAD:** `local var="value"`
**GOOD:** `_var="value"; ...; unset _var`

POSIX sh does not support `local`. Use unique prefixes (e.g., `_var`) and `unset` at function end.

### 5. No `[[ ]]` Test Syntax
**BAD:** `if [[ "$var" == "test" ]]; then`
**GOOD:** `if [ "$var" = "test" ]; then`

Use `[ ]` (test command) for POSIX compatibility.

### 6. No `function` Keyword
**BAD:** `function myfunc() { ... }`
**GOOD:** `myfunc() { ... }`

The `function` keyword is a bashism not supported in POSIX sh.

### 7. No Nested Functions
**BAD:** Define functions inside functions
**BAD:** Define functions inside subshells `( )`, if blocks, or loops
**GOOD:** Define ALL functions at top level

POSIX does not support nested function definitions. Functions defined inside subshells or blocks are not accessible at global scope and may cause undefined behavior.

### 8. Arithmetic Expansion Only
**BAD:** `let x++` or `(( x++ ))`
**GOOD:** `x=$((x + 1))`

Use `$(())` for arithmetic operations.

### 9. Check `cd` Operations
**BAD:** `cd /some/dir`
**GOOD:** `cd /some/dir || return` or `cd /some/dir || exit`

Always handle `cd` failures to prevent operations in wrong directories.

### 10. Validation Checklist
Before committing, ALWAYS verify:
```sh
# 1. Run evaltest.sh
./evaltest.sh script.sh

# 2. Run shellcheck in BusyBox mode
shellcheck -s busybox script.sh

# 3. Format with shfmt
shfmt -w -s -p -i 4 -ci -fn -sr -bn script.sh

# 4. Verify no awk/read/[[ ]]/function keywords
grep -n 'awk\|while read\|\[\[.*\]\]\|function' script.sh
```

### 11. No `source` or `.` for Loading Scripts
**BAD:** `source script.sh` or `. script.sh`
**GOOD:** `eval "$(sed '/^#/d; s/ #.*//' script.sh 2> /dev/null)" 2> /dev/null`

Use `eval` with `sed` to strip comments (including `# shellcheck disable=` directives) before execution for POSIX compliance. This is required for module loading in TWM.

### 12. Input Handling: Use `dd` Instead of `read`

The `read` command is **strictly prohibited** in all contexts. Use `dd` for all user input and file reading operations.

#### 12.1 Character-by-Character Input (Invisible Passwords, Single Keys)

**Pattern:** Read one character at a time without echo

```sh
# BAD: read -r -n 1 char
# GOOD:
char=$(dd bs=1 count=1 2> /dev/null)
if [ "$char" = "$(printf '\n')" ] || [ "$char" = "$(printf '\r')" ] || [ -z "$char" ]; then
    break
fi
```

**Examples from codebase:**
- `loginlogoff.sh:60,73` - Username/password input
- `requeriments.sh:96,122,170` - Menu selections
- `allies.sh:137` - Alliance configuration

#### 12.2 Line Input (Full Text Entry)

**Pattern:** Read entire line or fixed-size block

```sh
# BAD: read -r line
# GOOD for single line (~512 bytes):
input=$(dd bs=512 count=1 > /dev/null 2>&1) || input=default_value

# GOOD for larger input (~1KB):
UA=$(dd bs=1024 count=1 2> /dev/null)
```

**Examples from codebase:**
- `twm.sh:106` - Configuration wait with timeout
- `loginlogoff.sh:36` - Account selection timeout
- `online.sh:118` - General user input
- `crono.sh:55,63` - Timed command input
- `requeriments.sh:195` - User-Agent paste

#### 12.3 File Reading with `dd if=`

**Pattern:** Read file contents silently

```sh
# BAD: var=$(cat file)
# GOOD:
var=$(dd if="file" 2> /dev/null)

# Examples:
LANGUAGE=$(dd if="$twm_conf/lang_file" 2> /dev/null)
ACC=$(dd if="$TMP/acc_file" 2> /dev/null)
```

**Examples from codebase:**
- `loginlogoff.sh:29,108` - Account file reading
- `requeriments.sh:165,240,245,248,253` - Config file reading
- `requeriments.sh:183,201,209` - User-Agent file copying

#### 12.4 Timeout Pattern: `dd` + `sleep` Background + `pkill`

For inputs that should timeout automatically, use this pattern:

```sh
# Start timeout in background (e.g., 5 seconds)
(sleep 5s > /dev/null 2>&1 && pkill -SIGTERM -s 0 dd > /dev/null 2>&1) > /dev/null 2>&1 &

# Execute dd input
dd bs=512 count=1 > /dev/null 2>&1
result=$?

# Check result and cleanup
if [ "$result" -ne 0 ]; then
    # Timeout occurred - continue execution
    unset SOME_VARS
else
    # User provided input - cleanup sleep process
    pkill -SIGTERM -s 0 sleep > /dev/null 2>&1
    # Handle user input...
fi

# Always cleanup dd process
pkill -SIGTERM -s 0 dd > /dev/null 2>&1
```

**Key points:**
- All stderr/stdout redirected to `/dev/null` to hide warnings
- `pkill -SIGTERM -s 0` targets only processes in current session
- Exit code of `dd` indicates timeout (non-zero) vs user input (zero)
- Always cleanup both `sleep` and `dd` processes after use

**Examples from codebase:**
- `twm.sh:105-118` - Configuration reconfigure wait
- `loginlogoff.sh:35-47` - Account selection timeout
- `crono.sh:54-63` - Timed cron commands
- `online.sh:117-125` - Online status timeout

#### 12.5 Error Suppression for `dd`, `kill`, and `pkill`

**MANDATORY:** Always suppress error messages from these commands:

```sh
# BAD: pkill -SIGTERM dd  (may print "no process found")
# GOOD:
pkill -SIGTERM -s 0 dd > /dev/null 2>&1

# BAD: kill -9 $$
# GOOD:
kill -9 $$ 2> /dev/null

# BAD: dd bs=1 count=1
# GOOD:
dd bs=1 count=1 2> /dev/null
```

This prevents error messages from appearing when:
- No process matches the `pkill` pattern
- `dd` receives EOF or timeout
- `kill` targets already-terminated processes

**Validation Checklist:**
```sh
# Verify no read commands
grep -n 'read ' script.sh | grep -v 'already read'

# Verify dd usage patterns
grep -n 'dd bs=\|dd if=' script.sh

# Verify proper error suppression
grep -n 'dd\|pkill\|kill' script.sh | grep -v '>/dev/null\|2>/dev/null'
```
