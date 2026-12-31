#!/bin/bash
# Day 8. Writes in the folder day08 next to this file and in /srv/sai-shop,
# and adds the five users of Day 7 if they are missing.
#   bash day08.sh         builds the practice server (safe to run again)
#   bash day08.sh check   checks your work
cd "$(dirname "$0")" && mkdir -p day08 && cd day08 || exit 1
S=/srv/sai-shop

build() {
  for g in developers support; do sudo groupadd -f $g; done
  for u in asha ravi meera imran sneha; do id $u >/dev/null 2>&1 || sudo useradd -m -s /bin/bash $u; done
  for u in asha ravi sneha; do sudo usermod -aG developers $u; done
  for u in meera imran sneha; do sudo usermod -aG support $u; done

  sudo rm -rf $S; sudo mkdir -p $S; sudo chown "$(id -un):$(id -gn)" $S; sudo chmod 755 $S
  mkdir $S/site $S/secrets $S/shared
  printf '<h1>Sai Stationery</h1>\n' > $S/site/index.html
  printf 'practice-only-not-a-real-password\n' > $S/secrets/db-password.txt
  printf '#!/bin/bash\necho "Shop server started"\n' > $S/start.sh
  printf '#!/bin/bash\n# compares the stock again and again, without a pause\nwhile true; do :; done\n' > $S/stock-sync.sh
  chmod 700 $S/site; chmod 777 $S/site/index.html
  chmod 755 $S/secrets; chmod 644 $S/secrets/db-password.txt $S/start.sh $S/stock-sync.sh; chmod 755 $S/shared

  [ -f plan.csv ] || printf 'team,devices,subnet\nSales,50,\nGuests,25,\nOffice,20,\nServers,10,\n' > plan.csv
  [ -f exercises.txt ] || for n in 1 2 3 4 5 6 7 8 9 10; do printf '%s) \n' $n; done > exercises.txt
  [ -f report.md ] || cat > report.md <<'REPORT'
# Day 8: permissions, processes and subnets

## Permissions
- chmod 640 allows the owner, the group and all others this:
- The password file gets 600, because:

## Processes
- The program that ate the processor:
- I stopped it with this command:
- "Address already in use" means:

## Subnets
- The subnet I chose for Sales, and why this size:

## For my mentor
- The hardest part today:
- One question I still have:
REPORT
  echo "The practice server is ready: $S"
}

good=0; all=0
ok() { all=$((all + 1)); if [ "$1" = 0 ]; then good=$((good + 1)); echo "OK      $2"; else echo "TO FIX  $2 -> $3"; fi; }
val() { grep -F -m1 -- "- $1:" report.md 2>/dev/null | sed 's/^[^:]*://; s/^ *//; s/ *$//'; }   # the text after the colon
filled() { local x; for x in "$@"; do [ -n "$(val "$x")" ] || return 1; done; }
mode() { sudo stat -c %a "$1" 2>/dev/null; }

exercises() {   # compares fingerprints, so the answers are not in this file
  local line num a h right=0 f=(7cdb b70b 5d74 ff2b 6b2b 589d bcb5 9982 0fca 4c28)
  while IFS= read -r line; do
    num=${line%%)*}; a=$(printf '%s' "${line#*)}" | tr 'A-Z' 'a-z' | tr -d ' ,')
    case $num in [1-9]|10) h=$(printf 'q%s=%s' "$num" "$a" | sha256sum | cut -c1-4); [ "$h" = "${f[$((num - 1))]}" ] && right=$((right + 1));; esac
  done < exercises.txt
  echo $right
}

plan() {
python3 - <<'PY'
import csv, ipaddress, sys
office = ipaddress.ip_network('192.168.20.0/24'); nets = []; bad = []
need = {'Sales': 50, 'Guests': 25, 'Office': 20, 'Servers': 10}
for row in csv.DictReader(open('plan.csv')):
    team, text = (row.get('team') or '').strip(), (row.get('subnet') or '').strip()
    if team not in need: continue
    if not text or '/' not in text: bad.append(f'{team}: write a subnet like 192.168.20.0/26'); continue
    try: net = ipaddress.ip_network(text)
    except ValueError as e:
        bad.append(f'{team}: {text} is not the start of a block' if 'host bits' in str(e) else f'{team}: {text} is not a subnet'); continue
    if not net.subnet_of(office): bad.append(f'{team}: {text} is outside 192.168.20.0/24'); continue
    if net.num_addresses - 2 < need[team]: bad.append(f'{team}: {text} has room for {net.num_addresses - 2}, not {need[team]}')
    for t, other in nets:
        if net.overlaps(other): bad.append(f'{team} and {t} overlap')
    nets.append((team, net))
missing = set(need) - {t for t, _ in nets} - {b.split(':')[0] for b in bad}
bad += [f'{t}: line is missing' for t in sorted(missing)]
print('; '.join(bad)); sys.exit(1 if bad else 0)
PY
}

check() {
  [ -f report.md ] || { echo "Nothing to check yet. Run: bash day08.sh"; exit 1; }
  [ -d $S ] || { echo "The practice server is gone. Run: bash day08.sh"; exit 1; }
  echo "Day 8 check, $(date '+%d %b %Y %H:%M')"
  [ "$(mode $S/site)" = 755 ] && [ "$(mode $S/site/index.html)" = 644 ]; ok $? "website: everyone can read it, only you can change it" "folder site 755, index.html 644"
  [ "$(mode $S/secrets/db-password.txt)" = 600 ]; ok $? "password file: only you can read it" "it should be 600"
  [ "$(mode $S/start.sh)" = 755 ]; ok $? "start.sh can be started" "it should be 755"
  [ "$(sudo stat -c %G $S/shared)" = developers ] && [ "$(mode $S/shared)" = 2770 ]; ok $? "shared folder belongs to the developers" "chgrp developers and chmod 2770"
  sudo test -f $S/shared/plan.txt && [ "$(sudo stat -c %U $S/shared/plan.txt)" = asha ]; ok $? "asha wrote plan.txt into the shared folder" "step: Test it as Asha and Meera"
  filled "chmod 640 allows the owner, the group and all others this" "The password file gets 600, because"; ok $? "two answers about permissions" "fill the lines in report.md"
  ! pgrep -f stock-sync.sh >/dev/null; ok $? "stock-sync is stopped" "find it with ps and stop it with kill"
  ! pgrep -f 'http.server 8000' >/dev/null; ok $? "no web server left on port 8000" "find it with ps and stop it with kill"
  val "The program that ate the processor" | grep -qi stock && filled "I stopped it with this command" '"Address already in use" means'; ok $? "three answers about processes" "fill the lines in report.md"
  r=$(exercises); [ "$r" -eq 10 ]; ok $? "subnet exercises: $r of 10 right" "correct them on the page, copy them again"
  p=$(plan); ok $? "office plan" "$p"
  filled "The subnet I chose for Sales, and why this size"; ok $? "your reason for the Sales subnet" "fill the line in report.md"
  filled "The hardest part today" "One question I still have"; ok $? "two lines for your mentor" "last part of report.md"
  echo "$good of $all done"
  if [ "$good" = "$all" ]; then echo "Finished. Now send your work to GitHub."; else echo "Fix the lines above and run the check again."; fi
}

if [ "$1" = check ]; then check | tee check.txt; else build; fi