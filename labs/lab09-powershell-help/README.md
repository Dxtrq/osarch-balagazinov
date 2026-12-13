# Lab 9 — The help-system scavenger hunt

Pair: Damir Balagazinov (alone) · Machine: VirtualBox guest `lab02-windows` (Windows 11 Enterprise Evaluation, build 26300)
Date: 09.12.2026 · **PowerShell 7.7.0 (Core)**, help updated with `Update-Help -UICulture en-US` · no web search

Every command below is in the transcript [evidence/help-session.txt](evidence/help-session.txt) (`Start-Transcript`, each question starts with a `### Qn` line). The CMD part is in [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt).

**Step 0 went wrong first:** `winget install --id Microsoft.PowerShell` installed 7.7.0, but `& 'C:\Program Files\PowerShell\7\pwsh.exe'` was not found (`where.exe pwsh` later showed it under `C:\Users\dxtra\AppData\Local\Microsoft\WindowsApps\`), so my first transcript and my first `Update-Help` ran in **Windows PowerShell 5.1** — see [evidence/help-session-false-start-ps51.txt](evidence/help-session-false-start-ps51.txt), where `$PSVersionTable` says `5.1 … Desktop`. `where.exe pwsh` found the real path; I started `pwsh`, checked `7.7.0 Core`, and ran `Update-Help` again there. Check that the help was installed: `(Get-Help Get-Process -Examples).examples.example.Count` → `10` examples.

---
 
### Q1 — stop a service
**Answer:** `Stop-Service`; its parameter **`-Force`** — *"Forces the cmdlet to stop a service even if that service has dependent services."*
**Path:** `Get-Command -Verb Stop` → `Get-Help Stop-Service` → `Get-Help Stop-Service -Parameter Force`
**Note:** the plain `Get-Help Stop-Service` shows only the syntax (`-Force`, `-NoWait`, …) with no explanations. I first opened **`-Parameter NoWait`** — a dead end: its whole description is *"Indicates that this cmdlet uses the no wait option."*

### Q2 — list a folder, into every subfolder
**Answer:** `Get-ChildItem` (aliases `dir`, `ls`, `gci`); **`-Recurse`** — *"Gets the items in the specified locations and in all child items of the locations."* (`-Depth <n>` limits how deep it goes.)
**Path:** `Get-Command -Noun ChildItem` → `Get-Alias dir, ls` → `Get-Help Get-ChildItem -Parameter Recurse` → `Get-Help Get-ChildItem -Parameter Depth`

### Q3 — hidden files
**Answer:** Yes, there is more than one way:
- **`-Force`** — gets items *"that otherwise can't be accessed by the user, such as hidden or system files"* → normal **and** hidden items together;
- **`-Hidden`** — gets **only** hidden items (*"By default, `Get-ChildItem` doesn't display hidden items. Use the **Force** parameter to get hidden items."*);
- **`-Attributes Hidden`** (short form `H`, combinable: `-Attributes !Directory+Hidden`).

**Path:** `Get-Help Get-ChildItem -Parameter Hidden` → `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Parameter Attributes`
**Note:** the important difference — `-Hidden` hides everything that is *not* hidden — is only clear when the three help entries are read together.

### Q4 — 20 newest System events
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20` (ran it: 20 events from 1:05:54 to 1:14:22, newest first).
**Path:** `Get-Help Get-WinEvent -Examples | Select-String 'MaxEvents'` (**no output — dead end**) → `Get-Help Get-WinEvent -Parameter MaxEvents` → `Get-Help Get-WinEvent -Parameter Oldest` (*"By default, events are returned in newest-first order"*, so no sorting is needed) → retry `Get-Help Get-WinEvent -Examples | Out-String -Stream | Select-String 'MaxEvents'` (now it finds the example)
**Note:** `Select-String` found nothing the first time because `Get-Help` returns a help **object**, not lines of text; it has to be turned into text with `Out-String -Stream` first.

### Q5 — wildcards in `Get-Process -Name`
**Answer:** Yes. The help line: **`Accept wildcard characters?  true`**, and the description says *"You can specify multiple process names separated by commas and use wildcard characters."* Tested: `Get-Process -Name svc*` → 69 `svchost` processes.
**Path:** `Get-Help Get-Process -Parameter Name` → `Get-Process -Name svc*`

### Q6 — what is `gci`
**Answer:** `gci` is an alias of **`Get-ChildItem`**. All aliases of that command on this machine: **`dir`, `gci`, `ls`**.
**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — cmdlets whose noun is Item
**Answer:** **9**: `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.
**Path:** `Get-Command -Noun Item` → `(Get-Command -Noun Item).Count`

### Q8 — Create or New
**Answer:** **New**. `Get-Verb -Verb Create, New` returns only `New` (*"Creates a resource"*, group `Common`); `Create` is not an approved verb. The list of approved verbs comes from **`Get-Verb`** (*"Gets approved PowerShell verbs."*).
**Path:** `Get-Help about_*verb*` (**no topic — dead end**) → `Get-Command *verb*` → `Get-Help Get-Verb -Examples` → `Get-Verb -Verb Create, New` → `Get-Verb | Where-Object Verb -like 'Cr*'` (empty) → `Get-Help Get-Verb`
**Note:** a second dead end: I searched `about_Command_Precedence` for "approved" — nothing there.

### Q9 — memory properties of a process
**Answer:** `WorkingSet64` (alias **`WS`**), `PagedMemorySize64` (**`PM`**), `VirtualMemorySize64` (**`VM`**), `NonpagedSystemMemorySize64` (**`NPM`**), `PrivateMemorySize64`, `PeakWorkingSet64`, `PeakVirtualMemorySize64`. The short `WS/PM/VM/NPM` columns that `Get-Process` prints are **AliasProperty** entries pointing to the long names.
**Path:** `Get-Process | Get-Member` → `Get-Process | Get-Member | Where-Object Name -match 'Memory|WorkingSet|^WS$|^PM$|^VM$|^NPM$'`

### Q10 — type returned by Get-Service
**Answer:** **`System.ServiceProcess.ServiceController`**.
**Path:** `Get-Service | Get-Member` → `(Get-Service)[0].GetType().FullName`
**Note:** `Get-Member` printed `TypeName: System.Service.ServiceController#StartupType` — the first name in the type list PowerShell keeps for these objects, which is not the .NET class name. `.GetType().FullName` gave the real type.

### Q11 — comparison operators
**Answer:** **`about_Comparison_Operators`**; the case-sensitive equality operator is **`-ceq`** — *"To make a comparison operator case-sensitive, add a c after the -. For example, -ceq is the case-sensitive version of -eq."*
**Path:** `Get-Help about_*compar*` (only one match, so it printed the whole topic) → `Get-Help about_Comparison_Operators | Out-String -Stream | Select-String '-ceq'`
**Note:** the `Select-String` step printed the *entire* topic again instead of one line. `(Get-Help about_Comparison_Operators).GetType().FullName` → `System.String`: an about topic is one big string, not lines. For Q13 I split it on `'\n'` first, and that worked.

### Q12 — does a computer answer on TCP port 443
**Answer:** `Test-NetConnection example.com -Port 443` → `TcpTestSucceeded : True` (RemoteAddress 172.66.147.243). In PowerShell 7 also `Test-Connection example.com -TcpPort 443` → `True`.
**Path:** `Get-Command *port*` (**dead end** — matches Export-/Import-/Support…, 89 commands, nothing about TCP) → `Get-Command *Connection*` → `Get-Help Test-Connection -Parameter TcpPort` → `Get-Help Test-NetConnection -Parameter Port` → ran both
**Note:** `Test-NetConnection -Port` has **no description at all** in the local help, only the property table; `Test-Connection -TcpPort` is fully documented.

### Q13 — -WhatIf
**Answer:** `-WhatIf` *"Displays a message that describes the effect of the command, instead of executing the command"* (alias `wi`). The topic that explains it once for all commands: **`about_CommonParameters`**. Demo: `Stop-Service -WhatIf -Name Spooler` → *What if: Performing the operation "Stop-Service" on target "Print Spooler (Spooler)".* — the spooler kept running.
**Path:** `Get-Help Stop-Service -Parameter WhatIf` → `Get-Help about_*Common*` → `(Get-Help about_CommonParameters) -split '\n' | Select-String '^\s*-WhatIf' -Context 0,12` → the demo

### Q14 — objects to CSV without overwriting
**Answer:** **`Export-Csv`**; parameter **`-NoClobber`** — *"Use this parameter so that `Export-Csv` does not overwrite an existing file. By default … overwrites the file without warning."*
**Path:** `Get-Command -Verb Export -Noun *csv*` → `Get-Help Export-Csv -Parameter Force` (**wrong guess** — `-Force` is the opposite: it allows overwriting *read-only* files) → `Get-Help Export-Csv -Parameter NoClobber`

### Q15 — execution policy
**Answer:** Effective policy now: **`RemoteSigned`** (`Get-ExecutionPolicy -List`: only `LocalMachine` is set, the other scopes are `Undefined`). It is changed with **`Set-ExecutionPolicy`**, and **`-Scope CurrentUser`** changes it only for my user (*"CurrentUser - Affects only the current user"*), e.g. `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`.
**Path:** `Get-ExecutionPolicy` → `Get-ExecutionPolicy -List` → `Get-Command *ExecutionPolicy*` → `Get-Help Set-ExecutionPolicy -Parameter Scope` → `Get-Help Set-ExecutionPolicy -Examples | Out-String -Stream | Select-String 'CurrentUser'`

---

## Three of them in CMD — [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt)

| Q | CMD answer | Help I read | What I could not find |
|---|---|---|---|
| **Q1** stop a service | `sc stop Spooler` or `net stop Spooler` | `help` (list of built-in commands — **no service command in it**) → `sc /?` → `sc stop /?` → `sc stop` → `net help stop` → `net stop /?` | **No way to stop a service together with its dependents.** `net help stop` only warns *"some services are dependent on others. Stopping one service can stop others."*; `sc stop` documents only reason codes. Also: `sc /?` prints *"ERROR: Unrecognized command"* before its usage, and `sc stop /?` treats `/?` as a **service name** (`OpenService FAILED 123`) — help for an `sc` subcommand is the subcommand with no arguments. |
| **Q2** into every subfolder | `dir /s` (tested: `dir /s /b C:\dojo\a` → `a\b`, `a\b\c`) | `help dir` (same text as `dir /?`) → `/S  Displays files in specified directory and all subdirectories.` | Nothing missing; but no depth limit like `-Depth`. |
| **Q3** hidden files | `dir /a:h` (only hidden) or `dir /a` (everything, hidden included) | same `help dir` page: `/A  Displays files with specified attributes … H  Hidden files`; then `attrib /?` (`H  Hidden file attribute`) | Two ways, like PowerShell, but they are letters inside one switch (`/A:H`, `/A:-H`), not separate parameters. |

## Which help was harder — and why

CMD's help was harder, and the clearest example is Q1. In PowerShell, `Get-Command -Verb Stop` found `Stop-Service` without my knowing its name, and `Get-Help Stop-Service -Parameter Force` answered the "even with dependent services" part in one line. In CMD, `help` lists only cmd's built-in commands, so a service tool is not on it at all; I had to already know `sc` and `net`, and their help is inconsistent: `sc /?` prints an error before its usage, `sc stop /?` tries to stop a service called `/?`, `net stop /?` shows a two-line syntax, and none of them mentions dependent services except as a warning — the answer simply does not exist in CMD's help. PowerShell's help was not perfect either: `-NoWait` and `Test-NetConnection -Port` have no real description, and twice `Select-String` "failed" because help comes back as an object (Q4) or as one long string (Q11), not as lines of text — a dead end you only hit in a shell that passes objects. But PowerShell let me ask *what a command returns* (`Get-Member` told me in Q9 that `WS` is just an alias for `WorkingSet64`, and in Q10 that the real type differs from the name it printed), which CMD cannot do at all: `dir` gives text, and the help is the only description of it.

## AI use

Claude (Anthropic), via Claude Code: typed the commands into PowerShell 7 and cmd.exe on the guest (VirtualBox keyboard input), read the help output from the transcript, and drafted this README. Every path above is in `help-session.txt` in the order it was run, including the dead ends; the answers are quoted from the local help, no web search was used. Two lines were garbled by the keyboard input itself (a backtick arrived as `'`, and one `-WhatIf` lost characters) — both are visible in the transcript and were retyped.
