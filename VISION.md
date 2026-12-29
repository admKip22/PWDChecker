# Vision: PWDChecker
 
## Vision statement
A tool that tells you whether your password is exposed and/or weak, and why, without the password leaving your machine.
 
## Who it's for
People learning about password security, checking their own passwords or ones they are authorised to test.
 
## Current flow
1. Read the password from the user.
2. Check whether it appears in `rockyou.txt`. If so, advise changing it.
3. If not, check its strength. If weak, advise changing it.
4. Otherwise, report that it looks good.
 
## Principles
- **Private.** Input is hidden, and passwords are never logged, saved or sent anywhere.
- **Explains itself.** Every verdict comes with a reason.
- **Honest.** "Not in the list" does not mean "safe".
 
## Roadmap
1. **Core:** exact-line lookup in the wordlist and a length-based strength check.
2. **Better feedback:** flag repeats, sequences and common patterns such as `Summer2026!`.
3. **Hashes:** accept a hash, have the user confirm its type, and compare it with hashes of the wordlist entries (MD5, SHA-1, SHA-256).
4. **Later:** salted formats such as sha512crypt and bcrypt.
 
## Non-goals
- Attacking live accounts or login pages
- Competing with Hashcat or John the Ripper on speed
- Storing or managing passwords
 
## Open questions
- What counts as "too weak"?
- Should the user be able to choose another wordlis
