# Ticket 3 — The intern cannot see the shared folder

Pair: **Damir Balagazinov** (GitHub `Dxtrq`) — Linux guest · **Alikhan Baimagambet** (GitHub `evylit`) — Windows guest  
Date: 18 December 2026

| | Linux | Windows |
|---|---|---|
| Who | Damir Balagazinov | Alikhan Baimagambet |
| Machine | `lab01-ubuntu`, Ubuntu Server 26.04.1, VirtualBox NAT Network | `lab002-windows`, Windows 10 32-bit, VirtualBox NAT |
| Transcript | [transcript-linux.md](transcript-linux.md) | [transcript-windows.md](transcript-windows.md) |
| Root cause | false lines in `/etc/hosts` | DNS server set by hand to an address that does not answer |
| After the restart | names work | names work |

The explanation for Madina is in [explanation.md](explanation.md), the raw output in [evidence/](evidence/).

## 1. What was asked

> From: Madina S. (Accounts)  
> Subject: internet not working on the new machines
>
> The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting.

## 2. What was actually needed

**What the message already tells us**
- "I checked on my machine and everything is fine" — the office network, the router and the internet connection work. The problem is inside the two new machines, not outside them.
- "It was working on Friday" — these machines did work, so something on them changed since. We look for a changed setting, not for something that was never set up.

**Where the request is wrong**
- "The internet is broken" is the intern's guess, not a symptom. On both machines `8.8.8.8` answered while the fault was present. Only names could not be found.
- "Both new computers have the problem" sounds like one fault. It was two: the same complaint had a different cause on each machine, so copying the fix from one to the other would not have helped. We diagnosed each one separately.
- "Please fix today" asks for speed, but a quick workaround would come back or leave another hidden setting behind. The wrong setting itself has to be corrected, and the fix has to survive a restart.

**What the request left out, and what we assumed instead**

| Missing | What we assumed |
|---|---|
| Which shared folder, on which server, and what exactly the error says | "The shared folder" stands for any resource on the network. Done = each machine reaches the internet by IP **and** by name again. We did not test a real shared folder. |
| Whether other sites or folders open | `google.com` is a fair test of names, because it worked on both machines before the fault. |
| Who changed something after Friday, and what | Unknown. One network fault per machine, which the diagnosis has to find. |
| Whether the machines were restarted, and whether the problem survives a restart | We restart after the fix and test again. Only the after-restart result counts. |

## 3. What we did

### Linux (Damir)

Full path, 35 steps: [transcript-linux.md](transcript-linux.md).

1. **Address** — `10.0.2.3` looked wrong at first. It was a dead end: DHCP had given it, and the machine had the same address before the fault.
2. **Route and gateway** — the default route via `10.0.2.1` was there. I first pinged `10.0.2.2` by mistake, then the real gateway, which answered.
3. **Internet by IP** — `8.8.8.8` answered, so everything below names worked.
4. **Names** — `getent hosts google.com` returned `10.255.255.1`, a private address that cannot belong to Google.
5. **Local override** — `/etc/hosts` had four extra lines.

**Root cause.** Four lines under the comment `# local cache` in `/etc/hosts` sent google.com, ubuntu.com, github.com, overthewire.org and microsoft.com to `10.255.255.1`, where nothing answers. Linux reads this file before it asks the DNS server, so the correct DNS answer was never used.

**Fix**

| Step | What was done | Result |
|---|---|---|
| Temporary, to prove the cause | put `#` in front of the four lines and repeated the test that failed | google.com got its real address and answered |
| Look for a source | searched all of `/etc` for `10.255.255.1` | found only in `/etc/hosts` |
| Permanent | deleted the four lines and their comment | the file has only its original lines |

**Why this fix and not another:** changing the DNS server would not have helped, because the file is read first. Deleting the lines straight away would have been quicker, but switching them off first proved the cause while it was still easy to undo.

### Windows (Alikhan)

Full path, 26 steps: [transcript-windows.md](transcript-windows.md).

1. Checked from the bottom up: adapter, address, gateway, routes and `8.8.8.8` were all fine. `google.com` was not found.
2. Lost time on the firewall, the adapter, the address and the DNS cache. None of them was the cause.
3. Looked at the DNS setting and compared two servers. The configured one did not answer, the other one found the name straight away:

   ```bat
   netsh interface ip show dns
   nslookup google.com
   nslookup google.com 8.8.8.8
   ```

**Root cause.** The DNS server on the adapter had been set by hand to `10.255.255.53`, which does not answer.

**Fix**

```bat
netsh interface ip set dns Ethernet dhcp
ipconfig /flushdns
```

**Why this fix and not another:** typing in `8.8.8.8` by hand would also have made names work. But it leaves another manual setting that nobody will remember, and a public server does not know the names of office computers. The address on this adapter already came from DHCP, so DNS now comes from the same place.

### After the restart

| Test | Linux, before the fix | Linux, after the restart | Windows, before the fix | Windows, after the restart |
|---|---|---|---|---|
| Gateway | 4 of 4 | 4 of 4 | 4 of 4 | 4 of 4 |
| `8.8.8.8` | 4 of 4 | 4 of 4 | 4 of 4 | 3 of 4, the first one timed out |
| `google.com` becomes | `10.255.255.1` | a real Google address | nothing, the request times out | a real Google address |
| `ping google.com` | 0 of 4 | 4 of 4 | host not found | 4 of 4 |

On Linux `https://github.com`, one of the blocked names, also opened after the restart (`HTTP/2 200`). On Windows the first restart hung before Windows began to load, so the VM was powered off and started again.

On both machines the firewall was not turned off, the VirtualBox network settings were not changed and the snapshot `before-ticket3` was not restored: that would hide the fault, not repair it.

### Which shell made the fault easier to find

Both faults looked the same from outside: an IP address answers, a name does not. **bash was easier.**

- **bash:** `getent hosts google.com` prints the address that programs really get, including anything from `/etc/hosts`. The wrong answer `10.255.255.1` was visible at once, and the next check, `cat /etc/hosts`, showed the cause.
- **CMD:** `ping google.com` only says that it could not find the host. `ipconfig /all` did show the wrong DNS server in the second command, but as an ordinary line, and it does not say that it was set by hand. `netsh interface ip show dns` does ("Statically Configured"), but you have to know to ask for it.

The two faults were different, so this compares the tools on our two cases, not in general.

### Who did what

- **Linux:** Damir typed the commands that found the fault; Claude suggested the order and helped to read the output. The fix, the restart and the tests after it were run by a script that Claude wrote ([evidence/fix-ubuntu.ps1](evidence/fix-ubuntu.ps1)); Damir typed the passwords.
- **Windows:** Alikhan typed the commands of Part A. The commands of Part B (cause, fix, tests after the restart) were done with assistance, as marked in the transcript.
- **This README:** put together from our two separate reports with Claude.

AI use is also declared in the AI table of the repository's root README.

## 4. Evidence

### Linux

| File | What it proves |
|---|---|
| [linux-before-fault.txt](evidence/linux-before-fault.txt) | Before the fault (11:40) the machine had address 10.0.2.3/24, a default route via 10.0.2.1 and reached 8.8.8.8 and google.com — "it was working on Friday". 8.8.8.8 lost 2 of 4 packets on an unstable connection |
| [addr-before.txt](evidence/addr-before.txt), [route-before.txt](evidence/route-before.txt) | With the fault present, the address and the default route were correct |
| [gw-before.txt](evidence/gw-before.txt), [ip-before.txt](evidence/ip-before.txt) | With the fault present, the gateway and the internet by IP answered 4 of 4 |
| [dns-before.txt](evidence/dns-before.txt), [name-before.txt](evidence/name-before.txt) | The fault: google.com pointed to `10.255.255.1`, 100% loss |
| [hosts-before.txt](evidence/hosts-before.txt) | The root cause: four false lines in `/etc/hosts` |
| [hosts-fixed.txt](evidence/hosts-fixed.txt), [dns-fixed.txt](evidence/dns-fixed.txt), [name-fixed.txt](evidence/name-fixed.txt) | With the lines switched off, names worked again; 1 of 4 packets was lost |
| [search.txt](evidence/search.txt) | No other file in `/etc` contained the false address |
| [uptime-after.txt](evidence/uptime-after.txt) | The machine really was restarted after the fix |
| [hosts-after.txt](evidence/hosts-after.txt) | The false lines did not come back after the restart |
| [addr-after.txt](evidence/addr-after.txt), [route-after.txt](evidence/route-after.txt) | Address and route are the same as before the fix |
| [gw-after.txt](evidence/gw-after.txt), [ip-after.txt](evidence/ip-after.txt), [dns-after.txt](evidence/dns-after.txt), [name-after.txt](evidence/name-after.txt) | After the restart the gateway, the internet by IP and names all work, no loss |
| [web-after.txt](evidence/web-after.txt) | After the restart a resource on the network opens by name (`HTTP/2 200`) |
| [fix-ubuntu.ps1](evidence/fix-ubuntu.ps1) | The exact script that made the fix, the restart and the tests |

### Windows

| File | What it proves |
|---|---|
| [windows-before-fault.txt](evidence/windows-before-fault.txt) | IP and names both worked before the fault |
| [win-command-history.txt](evidence/win-command-history.txt) | The commands Alikhan typed, in order, with typos and dead ends |
| [win-interface-before.txt](evidence/win-interface-before.txt) | The adapter was enabled and connected |
| [win-ipconfig-before.txt](evidence/win-ipconfig-before.txt) | Address and gateway were fine, the DNS server was 10.255.255.53 |
| [win-route-before.txt](evidence/win-route-before.txt) | The default route was there, no extra persistent routes |
| [win-ping-during-fault.txt](evidence/win-ping-during-fault.txt) | Gateway and 8.8.8.8 replied, google.com was not found |
| [win-dns-before.txt](evidence/win-dns-before.txt) | The root cause: DNS was set by hand, that server was silent, another one answered |
| [win-hosts.txt](evidence/win-hosts.txt) | Nothing in the hosts file overrides names |
| [win-after-fix.txt](evidence/win-after-fix.txt) | DNS through DHCP, google.com replies again |
| [windows-after-reboot.txt](evidence/windows-after-reboot.txt) | The fix survived the restart |

## 5. What we would do differently

**Damir (Linux)**
1. **Compare with the "before" file first.** The dead end was the address: I expected `10.0.2.15`, the usual address in plain VirtualBox NAT. Our own `linux-before-fault.txt` already had `10.0.2.3`, so one look at it would have closed this question.
2. **Take the gateway from `ip route`, not from memory.** I pinged `10.0.2.2` although `ip route` had just shown `10.0.2.1`. It answered, which made a wrong test look like a good one.
3. **Save the output from the first command.** The first five commands were not saved to files, so I had to run them again before the fix.

**Alikhan (Windows)**
1. **Read every line of `ipconfig /all`.** The wrong DNS server was already visible in the second command, but I went on to the firewall and the adapter. Next time I would compare every line of that output with what is normal before running anything else.
2. **No fix commands before the cause is known.** I tried them one after another. Next time, once `8.8.8.8` replies and a name does not, I would go straight to `nslookup` with two different servers.
3. **Save `ipconfig /all` before the fault as well,** not only the pings. Then the changed line would show up by comparing two files.
