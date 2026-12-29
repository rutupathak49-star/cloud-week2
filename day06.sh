#!/bin/bash
# Day 6. Writes only inside the folder day06, next to this file.
#   bash day06.sh         builds the practice shop (safe to run again)
#   bash day06.sh check   checks your work
cd "$(dirname "$0")" && mkdir -p day06 && cd day06 || exit 1

build() {
  rm -rf shop
  mkdir -p shop/site shop/config shop/data shop/logs
  cd shop || exit 1
  printf 'Sai Stationery: web server folder\nsite = pages, data = orders, logs = what happened\n' > readme.txt
  printf 'Orders are copied to the backup server every night at 2.\n' > .backup-note
  printf '<h1>Sai Stationery</h1>\n<p>Notebooks, pens and exam pads.</p>\n' > site/index.html
  printf '<h1>Prices</h1>\n<p>Notebook 50, blue pen 10, exam pad 60</p>\n<p>Prices include tax.</p>\n<p>Ask for a discount above 20 pieces.</p>\n' > site/prices.html
  printf '<h1>Contact</h1>\n' > site/contact.html
  printf 'port=8080\ncity=Ahilyanagar\nmax_orders=200\n' > config/shop.conf
  printf 'order,item,city,amount\n101,Notebook,Pune,450\n102,Blue pen,Beed,120\n103,Exam pad,Pune,900\n104,Notebook,Nashik,300\n105,Stapler,Pune,250\n106,Notebook,Beed,1750\n107,Blue pen,Pune,80\n108,Exam pad,Nashik,600\n' > data/orders.csv
  for m in $(seq 1 40); do
    ip=203.0.113.$((20 + m % 7)); page='GET /index.html'; code=200
    case $((m % 5)) in 1) page='GET /prices.html';; 3) page='POST /order';; 4) page='GET /contact.html';; esac
    case $m in 14|15|17|18|20|21) page='POST /order'; code=500; ip=203.0.113.25;; 30) page='GET /old-page.html'; code=404;; esac
    printf '%s - - [29/Dec/2026:10:%02d:00 +0530] "%s HTTP/1.1" %s 512\n' "$ip" "$m" "$page" "$code"
  done > logs/access.log
  { for m in 14 15 17 18 20 21; do printf '10:%s ERROR cannot save order: No space left on device\n' "$m"; done
    printf '10:22 INFO old log files deleted, 2 GB free again\n'; } > logs/error.log
  cd ..

  [ -f commands.txt ] || { n=0; while IFS= read -r c; do n=$((n + 1)); printf '%s) %s  =\n' "$n" "$c"; done > commands.txt <<'LIST'
pwd
ls -la
cd site
ls -lh
cd ..
find . -name "*.html"
cat readme.txt
less logs/access.log
head -n 3 logs/access.log
tail -n 2 logs/access.log
wc -l logs/access.log
mkdir backup
cp config/shop.conf backup/
touch backup/test.txt
rm backup/test.txt
echo "Call the owner" > todo.txt
echo "Check the disk" >> todo.txt
mv todo.txt tasks.txt
grep " 404 " logs/access.log
grep -c "GET" logs/access.log
cut -d, -f3 data/orders.csv | sort | uniq -c
sort -t, -k4 -n data/orders.csv | tail -n 1
whoami
hostname
cat /etc/os-release
nproc
free -h
df -h /
du -sh .
ls --help | less
LIST
  }

  [ -f report.md ] || cat > report.md <<'REPORT'
# Day 6: Linux and the path of a web request

## The case: why did orders fail?
- Failed requests, how many:
- Page that failed:
- First failure, time:
- Last failure, time:
- Cause, from error.log:
- So that it doesn't happen again, I would:

## Web request
- Slowest stage in my timing (DNS, TCP, TLS or answer):
- What a listener can read with http but not with https:

## For my mentor
- The command I will use most, and why:
- One question I still have:
REPORT

  [ -f web-request.md ] || cat > web-request.md <<'DRAW'
# The path of a web request

```mermaid
sequenceDiagram
  participant B as My browser
  participant D as DNS server
  participant S as Web server
  B->>D: 1. What is the IP address of example.com? (UDP 53)
  D-->>B: 2. ...
  B->>S: 3. ...
```
DRAW
  echo "Your practice shop is ready: $(pwd)/shop"
}

good=0; all=0
ok() { all=$((all + 1)); if [ "$1" = 0 ]; then good=$((good + 1)); echo "OK      $2"; else echo "TO FIX  $2 -> $3"; fi; }
val() { grep -F -m1 -- "- $1:" report.md 2>/dev/null | sed 's/^[^:]*://; s/^ *//; s/ *$//'; }   # the text after the colon

check() {
  [ -d shop ] || { echo "No practice shop here. Run: bash day06.sh"; exit 1; }
  echo "Day 6 check, $(date '+%d %b %Y %H:%M')"
  [ -f shop/backup/shop.conf ] && [ ! -e shop/backup/test.txt ]; ok $? "backup folder holds only the copy of shop.conf" "commands 12 to 15"
  [ -f shop/tasks.txt ] && [ ! -e shop/todo.txt ] && [ "$(wc -l < shop/tasks.txt)" -eq 2 ]; ok $? "tasks.txt has 2 lines and todo.txt is gone" "commands 16 to 18"
  n=$(grep -cE '^[0-9]+\) .*  = *[^ ].*$' commands.txt); [ "$n" -ge 30 ]; ok $? "command sheet: $n of 30 explained" "write a few words after each ="
  want=$(grep -c ' 500 ' shop/logs/access.log); [ "$(val 'Failed requests, how many' | tr -dc 0-9)" = "$want" ]; ok $? "case: number of failed requests" "count the lines with code 500"
  val 'Page that failed' | grep -qi 'order'; ok $? "case: the page that failed" "read the lines you found with grep"
  f=$(grep ' 500 ' shop/logs/access.log | head -n 1 | cut -d: -f2,3); l=$(grep ' 500 ' shop/logs/access.log | tail -n 1 | cut -d: -f2,3)
  val 'First failure, time' | grep -q "${f#*:}" && val 'Last failure, time' | grep -q "${l#*:}"; ok $? "case: first and last failure" "use head and tail; write times like 10:05"
  val 'Cause, from error.log' | grep -qiE 'space|disk|full|storage'; ok $? "case: the cause" "read logs/error.log"
  [ -n "$(val "So that it doesn't happen again, I would")" ]; ok $? "case: your advice" "write one sentence"
  [ -f timing.txt ] && [ "$(grep -cE '^(DNS|TCP|TLS|First|Total) +[0-9.]+$' timing.txt)" -ge 5 ] && ! grep -qE '^(TLS|Total) +0\.0+$' timing.txt; ok $? "timing.txt has your 5 times" "do the timing step again"
  [ -n "$(val 'Slowest stage in my timing (DNS, TCP, TLS or answer)')" ] && [ -n "$(val 'What a listener can read with http but not with https')" ]; ok $? "web request: two answers" "fill the lines in report.md"
  if ls web-request.jpg web-request.jpeg web-request.png 2>/dev/null | grep -q .; then d=0; else
    arrows=$(grep -E '^ *[A-Z]+-?->>[A-Z]+: *[0-9]+\. *[^. ]' web-request.md); d=0
    [ "$(printf '%s\n' "$arrows" | grep -c .)" -ge 7 ] || d=1
    for w in TCP TLS HTTP; do printf '%s\n' "$arrows" | grep -q "$w" || d=1; done
  fi
  ok $d "drawing: 7 arrows or more, with the words TCP, TLS and HTTP" "finish web-request.md, or add a photo called web-request.jpg"
  [ -n "$(val 'The command I will use most, and why')" ] && [ -n "$(val 'One question I still have')" ]; ok $? "two lines for your mentor" "last part of report.md"
  echo "$good of $all done"
  if [ "$good" = "$all" ]; then echo "Finished. Now send your work to GitHub."; else echo "Fix the lines above and run the check again."; fi
}

if [ "$1" = check ]; then check | tee check.txt; else build; fi