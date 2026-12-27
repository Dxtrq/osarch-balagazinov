# osarch-balagazinov

Operating System Architecture — Innotech University, Almaty. Semester repository of Damir Balagazinov.

## Status

| Work | Folder | Status |
|---|---|---|
| Lab 0 — Inventory | [labs/lab00-inventory](labs/lab00-inventory/) | submitted |
| Lab 1 — First VM | [labs/lab01-first-vm](labs/lab01-first-vm/) | submitted |
| Lab 2 — Windows VM and network | [labs/lab02-windows-vm](labs/lab02-windows-vm/) | submitted |
| Lab 3 — Teardown | [labs/lab03-teardown](labs/lab03-teardown/) | submitted |
| Lab 4 — Partition, mirror, fail, recover | [labs/lab04-storage](labs/lab04-storage/) | resubmitted 21.11.2026 |
| Lab 5 — Encoding forensics | [labs/lab05-encoding](labs/lab05-encoding/) | resubmitted 21.11.2026 |
| Lab 6 — Processes and memory pressure | [labs/lab06-processes](labs/lab06-processes/) | 21.11.2026 |
| Lab 7 — CLI dojo | [labs/lab07-cli-dojo](labs/lab07-cli-dojo/) | 06.12.2026 |
| Lab 8 — Bandit 0–12 and bandit.sh | [labs/lab08-bandit](labs/lab08-bandit/) | --- |
| Lab 9 — PowerShell help scavenger hunt | [labs/lab09-powershell-help](labs/lab09-powershell-help/) | --- |
| Ticket 1 — VM build document | [tickets/ticket1-vm-build-doc](tickets/ticket1-vm-build-doc/) | --- |
| Ticket 2 — Office spec | [tickets/ticket2-office-spec](tickets/ticket2-office-spec/) | -- |
| Ticket 3 — Network fault diagnosis (pair with Alikhan Baimagambet) | [tickets/ticket3-network-fault](tickets/ticket3-network-fault/) | in progress |
| Tool of the Week — fzf (pair with Alikhan Baimagambet) | [tools/fzf.md](tools/fzf.md) | presented 03.11.2026 |

## Use of AI assistants

| Tool | Used in | What for |
|---|---|---|
| Claude (Anthropic), Claude Code | Lab 4 resubmission | Writing the scripts that run the fail/recover cycle and record evidence (`scripts/lab04-linux.sh`, `lab04-windows.ps1`), diagnosing the array that came up degraded after reboot, drafting the README. All commands ran on my VMs; the evidence is their real output. |
| Claude (Anthropic), Claude Code | Lab 5 resubmission | Finding the mismatch between the committed CSV and the evidence (Git `autocrlf`, BOM), rewriting `fix.sh`, regenerating evidence, combining my three screenshots into one image, README text. |
| Claude (Anthropic), Claude Code | Lab 6 | Writing `lab06-linux.sh` / `lab06-windows.ps1` (process facts, memory pressure, log extracts), explaining the tool differences, drafting the README. The experiment ran on my VMs. |
| Claude (Anthropic), Claude Code | Lab 7 | Typing the commands into the guest's Command Prompt through VirtualBox keyboard input, reading the forfiles and robocopy help with me, drafting the README. All 20 commands ran in cmd.exe on lab02-windows. |
| Claude (Anthropic), Claude Code | Lab 8 | Choosing the command for each Bandit level, writing bandit.sh, running ShellCheck, drafting the README. I pasted every password myself; no password is in the repository. |
| Claude (Anthropic), Claude Code | Lab 9 | Typing the help commands into PowerShell 7 and cmd.exe on the guest, reading the transcript, drafting the README. All paths are in the transcript, no web search. |
| Claude (Anthropic), Claude Code | Ticket 1 update | Capturing installer screenshots in a temporary VM, rewriting BUILD.md (troubleshooting table, check lines) and section 2 of the README. |
| Claude (Anthropic), Claude Code | Ticket 2 | Collecting dated prices from shop.kz, drafting the four builds and the README; for the resubmission: taking dated screenshots of every product page, replacing two out-of-stock parts, adding totals to budget.csv, entering the four builds in PCPartPicker (via Claude in Chrome). I checked the reasoning and the totals. |
| Claude (Anthropic), Claude Code | Ticket 3 (preparation) | Copying `t3-linux.sh` into the Linux guest and recording the before-fault output (I typed the password), taking the snapshot, drafting the README skeleton and section 2 before the diagnosis. The diagnosis itself is ours. |
| Claude (Anthropic), Claude Code | Tool of the Week | Running the fzf commands on my Windows host (Git Bash) to check them, correcting one line on slide 7, adding our names to the title slide, drafting `tools/fzf.md`. |
