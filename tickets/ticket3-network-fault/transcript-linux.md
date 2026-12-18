# Transcript — Linux guest

Machine: `lab01-ubuntu` (Ubuntu Server 26.04.1, bash) · Who: Damir Balagazinov  
Date: 18.12.2026 · Login after the fault: 07:18 UTC · Last test: 08:07 UTC (Almaty time = UTC + 5)

**How this table was made.** The commands are in the order they were run, including the dead ends. The table itself was put together right after the session, with Claude, from the terminal screenshots and the saved files in [evidence/](evidence/). Part A was typed by Damir, with Claude suggesting what to check next. Part B was run by a script that Claude wrote, [evidence/fix-ubuntu.ps1](evidence/fix-ubuntu.ps1); Damir typed the passwords.

## Part A — Finding the fault (typed by Damir)

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 1 | *(login screen)* | address `10.0.2.15`, the usual one in plain VirtualBox NAT | `IPv4 address for enp0s3: 10.0.2.3` | Suspicious: in plain NAT, `10.0.2.3` belongs to the DNS server. First guess: the machine has a wrong address. |
| 2 | `ip addr` | `enp0s3` UP, `10.0.2.15/24` | `enp0s3` UP, `10.0.2.3/24`, `dynamic`, lease 402 s | **Dead end.** `dynamic` means DHCP gave this address, nobody typed it in. The VM is on a NAT Network, not plain NAT, so `10.0.2.15` was the wrong expectation. [linux-before-fault.txt](evidence/linux-before-fault.txt) has the same `10.0.2.3`. Adapter and address are fine, next: the route. |
| 3 | `ip route` | a default route via `10.0.2.2` | `default via 10.0.2.1 dev enp0s3 proto dhcp` | There is a route out and it came from DHCP. The gateway is `10.0.2.1`, not `10.0.2.2`. |
| 4 | `ping -c 4 10.0.2.2` | a reply from the gateway | 4 of 4 replies, 0.455 ms on average | **Dead end.** This is not our gateway (see row 3). The local network works, but the gateway still has to be tested: row 10. |
| 5 | `ping -c 4 8.8.8.8` | a reply | 4 of 4 replies, 176 ms on average | The machine reaches the internet by IP, so address, route and gateway all work. What is left is names. |
| 6 | `getent hosts google.com` | a public Google address | `10.255.255.1  google.com www.google.com` | **There it is.** `10.x.x.x` is a private range, Google cannot be there. The second name on the line looks like an entry in `/etc/hosts`, not a DNS answer. |
| 7 | `mkdir -p ~/evidence` · `cd ~/evidence` | a folder for the output | created | Rows 2–6 were not saved to files. Repeat them with output to files before changing anything. |
| 8 | `ip addr > addr-before.txt` | the same as row 2 | `10.0.2.3/24`, `dynamic` — [file](evidence/addr-before.txt) | Saved. |
| 9 | `ip route > route-before.txt` | the same as row 3 | default via `10.0.2.1` — [file](evidence/route-before.txt) | Saved. |
| 10 | `ping -c 4 10.0.2.1 \| tee gw-before.txt` | a reply from the real gateway | 4 of 4, 0.770 ms — [file](evidence/gw-before.txt) | The gateway is reachable. This closes the gap left by row 4. |
| 11 | `ping -c 4 8.8.8.8 > ip-before.txt` | the same as row 5 | 4 of 4, 214 ms — [file](evidence/ip-before.txt) | Internet by IP works while the fault is present. |
| 12 | `getent hosts google.com > dns-before.txt` | the same wrong address | `10.255.255.1` — [file](evidence/dns-before.txt) | The fault repeats, it is not a one-time error. |
| 13 | `ping -c 4 google.com \| tee name-before.txt` | no reply | goes to `10.255.255.1`, 100% loss — [file](evidence/name-before.txt) | This is what the user sees as "the internet is broken". It is the test to repeat after the fix. |
| 14 | `cat /etc/hosts \| tee hosts-before.txt` | only `localhost`, `lab01` and the IPv6 lines | four more lines under `# local cache`, all `10.255.255.1`: google.com, ubuntu.com, github.com + overthewire.org, microsoft.com — [file](evidence/hosts-before.txt) | **Root cause.** The system reads this file before it asks DNS, so the false lines win. The comment is misleading: nothing is cached in this file. |
| 15 | `ls -l` | 7 files, none empty | 7 files, 42–743 bytes | The evidence from before the fix is saved. |
| 16 | `cat ip-before.txt dns-before.txt` | the output of rows 11 and 12 | the same output | Both files are good. Now it is safe to change something. |

## Part B — Fix, reboot and tests (run by the script)

The `if` checks of the script are not listed. It was written to stop before deleting anything if names still failed or if the false address was found in another file.

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 17 | `uptime -s` | the last start of the machine | `2026-12-18 07:17:50` | Written down to prove the reboot later. |
| 18 | `sudo sed -i 's/^10\.255\.255\.1/#&/' /etc/hosts` | `#` in front of the four false lines | done | **Temporary fix**: the lines are switched off but not deleted. |
| 19 | `cat /etc/hosts \| tee hosts-fixed.txt` | four lines starting with `#` | four lines starting with `#` — [file](evidence/hosts-fixed.txt) | Only the false lines were changed. |
| 20 | `getent hosts google.com > dns-fixed.txt` · `getent hosts github.com >> dns-fixed.txt` | public addresses | google.com `2a00:1450:4001:c25::8a` and three more, github.com `140.82.121.4` — [file](evidence/dns-fixed.txt) | The test from row 12 now gives real addresses. The cause is proved. |
| 21 | `ping -c 4 google.com > name-fixed.txt 2>&1` | 4 replies | 3 of 4 from `142.251.13.138`, 25% loss — [file](evidence/name-fixed.txt) | The name works. One packet was lost, but before the fault this connection also lost 2 of 4, so this does not point to a second fault. Check again after the reboot. |
| 22 | `sudo grep -rlF 10.255.255.1 /etc > search.txt` | only `/etc/hosts` | `/etc/hosts` — [file](evidence/search.txt) | No other file in `/etc` contains the false address, so nothing there should bring it back. |
| 23 | `sudo sed -i -e '/^# local cache$/d' -e '/^#10\.255\.255\.1[[:space:]]/d' /etc/hosts` | the four lines and their comment are gone | done | **Permanent fix**, in the file that caused the fault. |
| 24 | `cat /etc/hosts` | only the original lines | only `localhost`, `lab01` and the IPv6 lines | The file is clean. |
| 25 | `sudo systemd-run --quiet --on-active=2 --timer-property=AccuracySec=100ms systemctl reboot` | the machine restarts in 2 seconds | the connection closed, the machine restarted | Now check that the fix survives. |
| 26 | `timeout 90 systemctl is-system-running --wait` | `running` | `running` | The start is complete, the tests can begin. |
| 27 | `uptime -s \| tee uptime-after.txt` | later than row 17 | `2026-12-18 08:06:57` — [file](evidence/uptime-after.txt) | It really was restarted. |
| 28 | `cat /etc/hosts > hosts-after.txt` | no false lines | no false lines — [file](evidence/hosts-after.txt) | **After reboot:** the lines did not come back. |
| 29 | `ip addr > addr-after.txt` | `10.0.2.3/24`, `dynamic` | the same — [file](evidence/addr-after.txt) | The address is unchanged. |
| 30 | `ip route > route-after.txt` | the same as row 9 | identical — [file](evidence/route-after.txt) | The route is unchanged. |
| 31 | `ping -c 4 10.0.2.1 > gw-after.txt 2>&1` | 4 replies | 4 of 4, 0.473 ms — [file](evidence/gw-after.txt) | **After reboot:** the gateway works. |
| 32 | `ping -c 4 8.8.8.8 > ip-after.txt 2>&1` | 4 replies | 4 of 4, 215 ms — [file](evidence/ip-after.txt) | **After reboot:** the internet works by IP. |
| 33 | `ping -c 4 google.com > name-after.txt 2>&1` | 4 replies | 4 of 4 from `142.251.13.101`, 174 ms — [file](evidence/name-after.txt) | **After reboot:** the name works, and the loss from row 21 did not repeat. |
| 34 | `curl -sI --max-time 20 https://github.com > web-after.txt` | an HTTP answer | `HTTP/2 200` — [file](evidence/web-after.txt) | **After reboot:** a resource on the network opens by name. This stands for Madina's shared folder; github.com was one of the blocked names. |
| 35 | `getent hosts google.com > dns-after.txt` | public addresses | `2a00:1450:4001:c25::66` and three more — [file](evidence/dns-after.txt) | **After reboot:** names resolve to real addresses. The fault is fixed. |

Rows 31–35 were started at the same time, not one after another.
