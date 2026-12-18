# Ticket 3 — The intern cannot see the shared folder

> **Status: in progress, written BEFORE the diagnosis (18.12.2026).**
> Our VMs are ready and have not been broken yet. Sections 1 and 2 are what we can say from the message alone; sections 3–5 are filled in after another pair breaks the VMs and we find and fix the faults.

Pair: **Damir Balagazinov** — Linux guest (`lab01-ubuntu`) · **Alikhan Baimagambet** — Windows guest (his VM, name to be added).

| File | What it is | State |
|---|---|---|
| [transcript-linux.md](transcript-linux.md) | every command on the Linux guest, in order, with dead ends | empty, filled in during the session |
| [transcript-windows.md](transcript-windows.md) | the same for the Windows guest | empty, filled in during the session |
| [explanation.md](explanation.md) | three sentences for Madina | after the fix |
| [evidence/](evidence/) | raw command output as text | before-fault output for Linux so far |

## 1. What was asked

> From: Madina S. (Accounts)  
> Subject: internet not working on the new machines
>
> The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting.

## 2. What was actually needed

*Written before we touched the broken machines. We will check it against what we find.*

**What the message already tells us**
- "I checked on my machine and everything is fine" — the office network, the router and the internet connection work. The problem is inside the two new machines, not outside them.
- "It was working on Friday" — these machines did work, so something on them changed since. We are looking for a changed setting, not for something that was never set up.
- "Both new computers have the problem" — two machines, but not necessarily one cause. We will diagnose each one separately and not copy the fix from one to the other.

**Where the request is wrong**
- "The internet is broken" is the intern's guess, not a fact: Madina's machine proves the internet works. The real symptom is that the shared folder does not open. That can be the address, the route out, the name lookup, a local override or a block on the machine itself, so we check from the bottom up instead of starting where the error message points.
- "Please fix today" asks for speed, but a quick workaround (turning the firewall off, restarting until it works) would come back after the next restart. The fix has to survive a reboot.

**What the request left out, and what we assumed instead**

| Missing | What we assumed |
|---|---|
| Which shared folder, on which server, and what exactly the error says | "The shared folder" stands for any network resource. Done = each machine reaches the internet by IP **and** by name again. |
| What changed since Friday (updates, someone changing settings, a new program) | Unknown; one network fault per machine, which the diagnosis has to find. |
| Whether the machines were restarted, and whether the problem survives a restart | We restart after the fix and test again; only the after-restart result counts. |
| Whether anything else on these machines was touched | We fix only what we can show is broken, and record every command, including the ones that led nowhere. |

## 3. What I did

*After the diagnosis.* The path on each machine, the root cause of each fault, the fix, the after-reboot check, and which shell made the fault easier to find and why.

## 4. Evidence

| File | What it proves |
|---|---|
| [evidence/linux-before-fault.txt](evidence/linux-before-fault.txt) | Before the fault (18.12.2026 11:40) `lab01-ubuntu` had address 10.0.2.3/24, a default route via 10.0.2.1 and reached 8.8.8.8 and google.com — our "it was working on Friday". 8.8.8.8 lost 2 of 4 packets because the host connection was unstable. |
| `evidence/windows-before-fault.txt` | *to be added by Alikhan* |

Before the fault we also took a snapshot `before-ticket3` of the Linux VM (powered off). We will not use it to "fix" the fault: restoring a snapshot hides the fault, it does not repair it.

## 5. What I would do differently

*After the diagnosis.*
