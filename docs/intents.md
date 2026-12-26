# Intents v1

| Intent | Action | When |
|---|---|---|
| help | alert | Any help or distress phrase. Checked first, so it wins over the others |
| call | dial | Call phrase and exactly one known contact |
| call | ask_who | Call phrase with no known contact, or more than one |
| medicine | schedule | Which medicine, or when |
| medicine | check_taken | "Did I take it", or any unclear statement about a dose |
| medicine | log_taken | Clear statement that the dose was taken |
| unknown | | Nothing matched |

The router only decides the action. Placing calls, sending alerts and storing doses are not built yet.
