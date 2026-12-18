# Ticket 3, Ubuntu: remove the false 10.255.255.1 lines from /etc/hosts,
# reboot, and repeat the tests. Passwords are typed by the user only.

$target = 'dxtra@127.0.0.1'
$port = 2222

# The remote parts must not contain double quotes (Windows PowerShell 5.1 breaks them).
$before = @'
cd ~/evidence || exit 5
if ! grep -q '^10\.255\.255\.1' /etc/hosts; then
  echo 'STOP: there are no active 10.255.255.1 lines in /etc/hosts'
  cat /etc/hosts
  exit 4
fi
echo '== booted at:'; uptime -s

echo '== 1. Comment out the false lines (temporary fix)'
sudo sed -i 's/^10\.255\.255\.1/#&/' /etc/hosts || exit 6
cat /etc/hosts | tee hosts-fixed.txt

ping -c 4 google.com > name-fixed.txt 2>&1 &
p=$!
getent hosts google.com > dns-fixed.txt
getent hosts github.com >> dns-fixed.txt
sudo grep -rlF 10.255.255.1 /etc > search.txt
wait $p
ok=$?

echo '== 2. Names after the temporary fix'
cat dns-fixed.txt name-fixed.txt
echo '== 3. Files in /etc that contain 10.255.255.1'
cat search.txt

if [ $ok -ne 0 ] || [ ! -s dns-fixed.txt ] || grep -qF 10.255.255.1 dns-fixed.txt; then
  echo 'STOP: names still do not work, nothing deleted, no reboot'
  exit 2
fi
if grep -vqx /etc/hosts search.txt; then
  echo 'STOP: the address is also in another file, nothing deleted, no reboot'
  exit 3
fi

echo '== 4. Delete the false lines (permanent fix)'
sudo sed -i -e '/^# local cache$/d' -e '/^#10\.255\.255\.1[[:space:]]/d' /etc/hosts || exit 6
cat /etc/hosts
echo '== 5. Reboot'
sudo systemd-run --quiet --on-active=2 --timer-property=AccuracySec=100ms systemctl reboot || exit 7
exit 0
'@

$after = @'
cd ~/evidence || exit 5
timeout 90 systemctl is-system-running --wait
echo '== booted at:'; uptime -s | tee uptime-after.txt
gw=$(ip route | awk '/^default/ {print $3; exit}')

cat /etc/hosts > hosts-after.txt
ip addr > addr-after.txt
ip route > route-after.txt
ping -c 4 $gw > gw-after.txt 2>&1 & p1=$!
ping -c 4 8.8.8.8 > ip-after.txt 2>&1 & p2=$!
ping -c 4 google.com > name-after.txt 2>&1 & p3=$!
curl -sI --max-time 20 https://github.com > web-after.txt & p4=$!
getent hosts google.com > dns-after.txt; r5=$?
wait $p1; r1=$?
wait $p2; r2=$?
wait $p3; r3=$?
wait $p4; r4=$?

for f in hosts route gw ip dns name; do echo; echo == $f-after.txt; cat $f-after.txt; done
echo; echo '== web-after.txt (first lines)'; head -n 3 web-after.txt
echo
echo RESULT gateway=$r1 internet=$r2 name-ping=$r3 web=$r4 dns=$r5 '(0 = OK)'
if grep -qF 10.255.255.1 /etc/hosts; then echo 'RESULT false lines CAME BACK'; else echo 'RESULT false lines are gone'; fi
ls -l
'@

function Test-SshBanner {
    $client = New-Object Net.Sockets.TcpClient
    try {
        if (-not $client.ConnectAsync('127.0.0.1', $port).Wait(2000)) { return $false }
        $stream = $client.GetStream()
        $stream.ReadTimeout = 2000
        $buffer = New-Object byte[] 4
        $read = $stream.Read($buffer, 0, 4)
        return ([Text.Encoding]::ASCII.GetString($buffer, 0, $read) -eq 'SSH-')
    } catch {
        return $false
    } finally {
        $client.Close()
    }
}

function Wait-Ssh([bool]$Up, [int]$Seconds) {
    $limit = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $limit) {
        if ((Test-SshBanner) -eq $Up) { return $true }
        Start-Sleep -Seconds 1
    }
    return $false
}

Write-Host 'PART 1. Type the Ubuntu password twice: for the login, then for sudo.' -ForegroundColor Cyan
ssh -t -p $port $target ($before -replace "`r`n", "`n")
$code = $LASTEXITCODE
if ($code -ne 0) {
    Write-Host "STOPPED after part 1, code $code. No reboot was started." -ForegroundColor Yellow
    exit $code
}

Write-Host 'Waiting for Ubuntu to restart...' -ForegroundColor Cyan
if (-not (Wait-Ssh $false 90)) { Write-Host 'STOPPED: Ubuntu did not go down.' -ForegroundColor Yellow; exit 10 }
if (-not (Wait-Ssh $true 240)) { Write-Host 'STOPPED: Ubuntu does not answer over SSH after the reboot.' -ForegroundColor Yellow; exit 11 }

Write-Host 'PART 2. Ubuntu is back. Type the password once more.' -ForegroundColor Cyan
ssh -t -p $port $target ($after -replace "`r`n", "`n")
Write-Host "FINISHED, code $LASTEXITCODE" -ForegroundColor Green
