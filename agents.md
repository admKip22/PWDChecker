# AGENTS.md
 
## Project overview
`pwdchecker.sh` is a Kali Linux Bash script that checks a password against `rockyou.txt`, evaluates its strength and writes a text report. It runs locally with no network requests.
 
Do not change verdicts, messages or strength thresholds unless asked.
 
Reports may reveal password length and missing character types. Do not commit them (`password-report-*.txt`).
 
## Security rules
- Never print, log or save the password or any part of it.
- Never pass it as a command-line argument or environment variable. Keep the `grep -f <(printf ...)` pattern.
- Do not enable `set -x`.
- Keep `umask 077`.
 
## Error handling
`grep` exit code 1 means no match; 2 or higher is an error. Never treat an error as "no match".
 
## Testing
- Run `shellcheck pwdchecker.sh`.
- There are no automated tests. Test manually on Kali with made-up passwords: listed, weak, strong, empty, and ones with spaces, backslashes, leading `-` or regex characters.
