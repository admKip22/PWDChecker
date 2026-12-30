# Password Checker

A Bash script for Kali Linux that checks a password against the local `rockyou.txt` wordlist, evaluates a few basic password rules, and saves a text report.

> **Scope:** This README describes the **original, single-run script**, not the later looping versions. Each execution checks one password and then exits.

## Requirements

- Kali Linux (`/etc/os-release` must report `ID=kali`)
- Bash
- A readable, uncompressed wordlist at `/usr/share/wordlists/rockyou.txt`
- Standard utilities: `grep`, `date`, `mktemp`, and `cat`

## Setup

Save the original script as `pwdchecker.sh`.

If the wordlist is missing, install it:

```bash
sudo apt update
sudo apt install -y wordlists
```

If the wordlist is present only as `rockyou.txt.gz`, decompress it:

```bash
sudo gunzip /usr/share/wordlists/rockyou.txt.gz
```

Make the script executable:

```bash
chmod +x pwdchecker.sh
```

## Usage

Run the script from a terminal:

```bash
./pwdchecker.sh
```

Enter the password when prompted and press **Enter**. Input is hidden while typing. The script checks the password, prints the report, saves it to a file, and exits. Run the script again to check another password.

## How it works

1. Verifies that the operating system is Kali Linux.
2. Verifies that `/usr/share/wordlists/rockyou.txt` exists and is readable.
3. Reads one password without displaying the characters on screen.
4. Uses `grep` to look for an exact, whole-line match in `rockyou.txt`.
5. Checks whether the password has at least **14 characters**, a lowercase letter, an uppercase letter, and a digit.
6. Produces a verdict and writes a report.

### Possible results

| Result | Meaning |
| --- | --- |
| `FOUND IN ROCKYOU.TXT - CHANGE PASSWORD` | An exact match was found in the wordlist. |
| `WEAK PASSWORD - CHANGE PASSWORD` | No match was found, but at least one of the basic rules failed. |
| `STRONG PASSWORD` | No match was found and all four rules passed. This does **not** guarantee security. |

## Reports

The script creates a uniquely named report in the **current working directory** using a pattern like:

```text
password-report-YYYYMMDD-HHMMSS-XXXXXX.txt
```

Each report includes the date and time, wordlist path, verdict, summary, and (when applicable) reasons for a weak result. The report does **not** contain the password or password fragments.

The script sets `umask 077`, and `mktemp` creates a private report file. Protect the reports nonetheless, since they reveal information about passwords being tested.

## Security notes and limitations

- Only check passwords you own or have permission to test.
- The password is not included in the `grep` command-line arguments and is not deliberately written to the report.
- Avoid shell tracing (`bash -x`) with real passwords, as it can expose sensitive input.
- A password absent from `rockyou.txt` is not necessarily safe. The script checks only one local wordlist and simple character rules; it does not measure actual resistance to guessing or check other breach datasets.
- The original script runs **once per execution**. It does not loop or support a Ctrl+C-controlled repeated-check mode.

## Troubleshooting

**`This script must be run on Kali Linux`**  
The script intentionally refuses to run on other operating systems.

**`rockyou.txt was not found`**  
Install the `wordlists` package or confirm the file path.

**`rockyou.txt is still compressed`**  
Decompress the `.gz` file as shown above.

**`Cannot read ...`**  
Check the file's read permissions.

**The script checks only one password**  
That is expected behavior for the original version. Start it again for another check.


### Example of report after inputting a strong password
<img width="246" height="142" alt="Skärmbild 2026-12-30 100359" src="https://github.com/user-attachments/assets/26af4cd4-23e2-4dbe-899a-dd4adbcd8038" />

## Flowchart for the project
<img width="508" height="372" alt="Skärmbild 2026-12-22 161837" src="https://github.com/user-attachments/assets/3ec36f1e-78c1-4c44-b000-edaaea2dd7bc" />
