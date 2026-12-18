# Transcript - Windows guest

Machine: `lab002-windows`, Windows 10 32-bit (build 10240), VirtualBox NAT, one adapter (`Ethernet`)
Shell: CMD
Worked on by: Baimagambet Alikhan
Date: 18 December 2026. The guest clock still showed 7 December until the final restart, so some outputs carry that date.

Snapshot before the fault: `before-ticket3`. It was not restored.

## Before the fault

| Command | Expected | Got | Concluded |
|---|---|---|---|
| `mdkir %lab002%\ticket3\evidence` | folder created | `'mdkir' is not recognized` | typo, it is `mkdir` |
| `mkdir %lab002%\ticket3\evidence`, then `cd ticket3` | to be inside `ticket3` | `The system cannot find the path specified` | there is no variable called `lab002`, so CMD made a folder literally named `%lab002%`; repeated without it |
| `ping 8.8.8.8` | reply | 4 of 4 replies, average 99 ms | internet works by IP |
| `ping google.com` | reply | 4 of 4 replies from 173.194.220.138 | names work too; this is "it was working on Friday" ([windows-before-fault.txt](evidence/windows-before-fault.txt)) |

## Part A - search, commands I typed

The order is from [win-command-history.txt](evidence/win-command-history.txt). Rows marked * link to output that was captured again a few minutes later, with the fault still in place.

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 1 | `netsh interface show interface` | adapter enabled and connected | Enabled, Connected ([output](evidence/win-interface-before.txt))* | the adapter is fine |
| 2 | `ipconfig /all` (first `type` failed: I wrote `ipcondig`) | address 10.0.2.x, gateway 10.0.2.2 | 10.0.2.15, mask 255.255.255.0, gateway 10.0.2.2, DNS server 10.255.255.53 ([output](evidence/win-ipconfig-before.txt))* | address and gateway are fine. The DNS server was already visible here, but I did not notice it |
| 3 | `ping 10.0.2.2` | reply | reply, under 1 ms ([output](evidence/win-ping-during-fault.txt))* | the gateway is reachable |
| 4 | `route print` | default route through 10.0.2.2 | it is there, Persistent Routes: None ([output](evidence/win-route-before.txt))* | routing is fine |
| 5 | `ping 8.8.8.8` | reply | reply, 0% loss ([output](evidence/win-ping-during-fault.txt))* | the internet itself works |
| 6 | `nslookup google.com` | an address | the output was not saved; the same command with the fault still in place is row 16 | not used at this point: the next checks went to the hosts file, the firewall and the adapter |
| 7 | `ping google.com` (and once `google.co,` by mistake) | reply, as before the fault | `Ping request could not find host google.com. Please check the name and try again.` | the name does not turn into an address |
| 8 | `type C:\Windows\System32\drivers\etc]hosts` | the hosts file | an error, the exact text was not saved | typo, `]` instead of `\`, so the hosts file was not checked at this point |
| 9 | `netsh advfirewall show allprofiles` | outgoing traffic allowed | `BlockInbound,AllowOutbound` in the profiles I looked at | dead end: the firewall policy is not blocking outgoing traffic |
| 10 | `netsh inteface set interface "Ethernet" admin=enabled` (3 tries, different wording) | adapter enabled | `The following command was not found` | dead end: typo in `interface`, and the adapter was already enabled in row 1 |
| 11 | `netsh interface ip set address "Ethernet" dhcp` | address set to automatic | `DHCP is already enabled on this interface.` | dead end: the address was never the problem |
| 12 | `ipconfig /flushdns` | names work again | cache flushed, `google.com` still not found (see row 14) | dead end: it clears the cache but does not change which DNS server is used |
| 13 | `route delete <>` | - | `> was unexpected at this time.` | dead end: I copied a placeholder, and there was no extra route to delete (row 4) |

## Part B - cause and fix, done with assistance

I did not type the commands in this part myself.

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 14 | `ping 10.0.2.2`, `ping 8.8.8.8`, `ping google.com` | - | the first two reply, `google.com` is not found ([output](evidence/win-ping-during-fault.txt)) | only name resolution is broken |
| 15 | `netsh interface ip show dns` | DNS configured through DHCP | `Statically Configured DNS Servers: 10.255.255.53` ([output](evidence/win-dns-before.txt)) | someone set the DNS server by hand |
| 16 | `nslookup google.com` | an address | `DNS request timed out`, server 10.255.255.53 ([output](evidence/win-dns-before.txt)) | this server does not answer |
| 17 | `nslookup google.com 8.8.8.8` | an address, if only the configured server is bad | 142.251.143.142 ([output](evidence/win-dns-before.txt)) | proof: with another DNS server the same name resolves, so the cause is the setting |
| 18 | `type C:\Windows\System32\drivers\etc\hosts` | only comment lines | only comment lines ([output](evidence/win-hosts.txt)) | nothing local overrides names |
| 19 | `netsh interface ip set dns Ethernet dhcp`, `ipconfig /flushdns` | DNS automatic again | no error | the wrong setting itself is removed, not worked around |
| 20 | `netsh interface ip show dns Ethernet` | through DHCP | `DNS servers configured through DHCP: 192.168.0.1` ([output](evidence/win-after-fix.txt)) | the setting is correct |
| 21 | `ping 8.8.8.8`, `ping google.com` | replies | 0% loss on both ([output](evidence/win-after-fix.txt)) | the test that failed now passes |

## After the restart

Also Part B, not typed by me.

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 22 | `shutdown /r /t 0` | Windows restarts | the VM hung on the iPXE screen, before Windows started | not related to the fault; the VM was powered off and started again |
| 23 | `netsh interface ip show dns Ethernet` | through DHCP | DHCP, 192.168.0.1 ([output](evidence/windows-after-reboot.txt)) | the fix survived the restart |
| 24 | `ping 10.0.2.2` | reply | 0% loss ([output](evidence/windows-after-reboot.txt)) | gateway works |
| 25 | `ping 8.8.8.8` | reply | 3 of 4 replies, the first one timed out ([output](evidence/windows-after-reboot.txt)) | internet works; one packet was lost |
| 26 | `ping google.com`, `nslookup google.com` | an address and replies | 0% loss, answer from 192.168.0.1 ([output](evidence/windows-after-reboot.txt)) | names work after the restart |

The brief's "shared folder" stands for any network resource, so `google.com` was used as the target.

## Root cause

The DNS server on the `Ethernet` adapter had been set by hand to 10.255.255.53, which does not answer. Everything that used an IP address worked, everything that used a name failed.
