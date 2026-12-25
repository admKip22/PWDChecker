#!/usr/bin/env bash
#
# check-password.sh
# Checks a password against rockyou.txt and writes a text report.
# The password itself is never written to disk.

set -euo pipefail
umask 077

WORDLIST="/usr/share/wordlists/rockyou.txt"

# --- 1. Verify this is Kali Linux -----------------------------------------
if [[ ! -r /etc/os-release ]]; then
    echo "Cannot verify the operating system: /etc/os-release is missing." >&2
    exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release

if [[ "${ID:-}" != "kali" ]]; then
    echo "This script must be run on Kali Linux (detected: ${PRETTY_NAME:-unknown})." >&2
    exit 1
fi

# --- 2. Verify rockyou.txt is present and readable ------------------------
if [[ ! -f "$WORDLIST" ]]; then
    if [[ -f "${WORDLIST}.gz" ]]; then
        echo "rockyou.txt is still compressed. Decompress it first:" >&2
        echo "  sudo gunzip ${WORDLIST}.gz" >&2
    else
        echo "rockyou.txt was not found at $WORDLIST." >&2
        echo "Install Kali's wordlists package with:" >&2
        echo "  sudo apt update && sudo apt install -y wordlists" >&2
    fi
    exit 1
fi

if [[ ! -r "$WORDLIST" ]]; then
    echo "Cannot read $WORDLIST. Check its permissions." >&2
    exit 1
fi

# --- 3. Read the password without echoing it ------------------------------
printf 'Enter the password to check: '
if ! IFS= read -r -s password; then
    printf '\nNo password entered.\n' >&2
    exit 1
fi
printf '\n'

# --- 4. Search rockyou.txt ------------------------------------------------
# -F: fixed string, -x: whole line, -q: quiet, -f: read the pattern from the
# process substitution so the password does not appear in grep's arguments.
grep_status=0
grep -Fqx -f <(printf '%s\n' "$password") "$WORDLIST" || grep_status=$?

case "$grep_status" in
    0) in_wordlist=1 ;;
    1) in_wordlist=0 ;;
    *)
        echo "Searching $WORDLIST failed (grep exit code $grep_status)." >&2
        exit 1
        ;;
esac

# --- 5. Evaluate length and character variety -----------------------------
length=${#password}
has_lower=0
has_upper=0
has_digit=0

if [[ "$password" =~ [[:lower:]] ]]; then has_lower=1; fi
if [[ "$password" =~ [[:upper:]] ]]; then has_upper=1; fi
if [[ "$password" =~ [[:digit:]] ]]; then has_digit=1; fi

weak_reasons=()
if (( length < 14 )); then
    weak_reasons+=("It should be at least 14 characters (current length: $length).")
fi
if (( has_lower == 0 )); then
    weak_reasons+=("It does not contain a lowercase letter.")
fi
if (( has_upper == 0 )); then
    weak_reasons+=("It does not contain an uppercase letter.")
fi
if (( has_digit == 0 )); then
    weak_reasons+=("It does not contain a number.")
fi

# The password is no longer needed after this point.
unset password

# --- 6. Decide the result and write the report ----------------------------
if (( in_wordlist )); then
    verdict="FOUND IN ROCKYOU.TXT - CHANGE PASSWORD"
    summary="Your password appears in rockyou.txt. You should change your password."
elif (( ${#weak_reasons[@]} > 0 )); then
    verdict="WEAK PASSWORD - CHANGE PASSWORD"
    summary="Your password was not found in rockyou.txt, but it is considered weak. You should still change your password."
else
    verdict="STRONG PASSWORD"
    summary="Your password was not found in rockyou.txt. Looks good!"
fi

timestamp="$(date '+%Y-%m-%d %H:%M:%S %Z')"
stamp="$(date '+%Y%m%d-%H%M%S')"
report_file="$(mktemp --suffix=.txt "password-report-${stamp}-XXXXXX")"

{
    printf 'Password Security Report\n'
    printf '========================\n'
    printf 'Generated:         %s\n' "$timestamp"
    printf 'Wordlist checked:  %s\n\n' "$WORDLIST"
    printf 'Result: %s\n\n' "$verdict"
    printf '%s\n' "$summary"

    if (( in_wordlist == 0 && ${#weak_reasons[@]} > 0 )); then
        printf '\nReasons:\n'
        printf '  - %s\n' "${weak_reasons[@]}"
    fi

    printf '\nNo password or password fragment was saved in this report.\n'
} > "$report_file"

printf '\nReport saved to: %s\n\n' "$report_file"
cat "$report_file"
