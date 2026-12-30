#!/bin/bash
# Day 7. Writes only inside the folder day07, next to this file.
#   bash day07.sh         builds the messy folder (safe to run again)
#   bash day07.sh check   checks your work
cd "$(dirname "$0")" && mkdir -p day07 && cd day07 || exit 1

build() {
  rm -rf uploads office office-backup.tar.gz
  mkdir uploads
  for m in 10 11 12; do printf 'Invoice for 2026-%s\nSai Stationery\n' "$m" > "uploads/invoice-2026-$m.txt"; done
  for p in notebook pen pad; do printf 'practice file, not a real photo\n' > "uploads/photo-$p.jpg"; done
  printf 'Notebook 45, blue pen 8\n' > "uploads/old prices.txt"
  printf 'server started\n' > uploads/app.log
  printf 'server started\nserver stopped\n' > uploads/app-old.log
  for t in 1 2 3; do printf 'x\n' > "uploads/copy$t.tmp"; done

  [ -f report.md ] || cat > report.md <<'REPORT'
# Day 7: files, users and IP addresses

## Users and groups
- Nobody should work as root all day, because:
- If I forget the a in usermod -aG, this happens:

## My IP addresses (only the first two parts, like 192.168.x.x)
- Laptop, private:
- Phone on Wi-Fi, private:
- Codespace, private:
- Laptop, public:
- Phone on mobile data, public:
- Codespace, public:
- Laptop and phone on the same Wi-Fi share one public address, because:
- Does the shop's database server need a public address, and why:

## For my mentor
- The hardest part today:
- One question I still have:
REPORT
  echo "The messy folder is ready: $(pwd)/uploads"
}

good=0; all=0
ok() { all=$((all + 1)); if [ "$1" = 0 ]; then good=$((good + 1)); echo "OK      $2"; else echo "TO FIX  $2 -> $3"; fi; }
val() { grep -F -m1 -- "- $1:" report.md 2>/dev/null | sed 's/^[^:]*://; s/^ *//; s/ *$//'; }   # the text after the colon
ingroup() { id -nG "$1" 2>/dev/null | tr ' ' '\n' | grep -qx "$2"; }
filled() { local x; for x in "$@"; do [ -n "$(val "$x")" ] || return 1; done; }

check() {
  [ -f report.md ] || { echo "Nothing to check yet. Run: bash day07.sh"; exit 1; }
  echo "Day 7 check, $(date '+%d %b %Y %H:%M')"
  [ "$(ls office/invoices/2026/invoice-2026-*.txt 2>/dev/null | wc -l)" -eq 3 ]; ok $? "3 invoices in office/invoices/2026" "step: Move many files at once"
  [ "$(ls office/photos/*.jpg 2>/dev/null | wc -l)" -eq 3 ]; ok $? "3 photos in office/photos" "step: Move many files at once"
  [ "$(ls office/logs/*.log 2>/dev/null | wc -l)" -eq 2 ]; ok $? "2 logs in office/logs" "step: Move many files at once"
  [ -f office/old-prices.txt ]; ok $? "old-prices.txt in office, without a space in its name" "step: A name with a space"
  [ -d office ] && [ ! -e uploads ] && [ -z "$(find office -name '*.tmp')" ]; ok $? "no .tmp files left and uploads is gone" "step: Delete with care"
  [ "$(tar -tzf office-backup.tar.gz 2>/dev/null | grep -c 'invoice-2026')" -eq 3 ]; ok $? "the backup holds the invoices" "step: Pack a backup"
  ingroup asha developers && ingroup ravi developers; ok $? "asha and ravi are in developers" "run team.sh, then: id ravi"
  ingroup meera support && ingroup imran support; ok $? "meera and imran are in support" "run team.sh, then: id meera"
  ingroup sneha developers && ingroup sneha support; ok $? "sneha is in both groups" "add her to both in team.sh"
  [ "$(cat team.sh 2>/dev/null | grep -c '^sudo useradd')" -ge 5 ] && [ "$(cat team.txt 2>/dev/null | grep -c 'uid=')" -ge 5 ]; ok $? "team.sh makes 5 users and team.txt shows them" "steps: Write team.sh, Prove it"
  filled "Nobody should work as root all day, because" "If I forget the a in usermod -aG, this happens"; ok $? "two answers about users" "fill the lines in report.md"
  filled "Laptop, private" "Phone on Wi-Fi, private" "Codespace, private" "Laptop, public" "Phone on mobile data, public" "Codespace, public"; ok $? "six address lines filled" "write phone only or no laptop where you can't look"
  bad=0; for x in "Laptop, public" "Phone on mobile data, public" "Codespace, public"; do val "$x" | grep -qE '([0-9]+\.){3}[0-9]+' && bad=1; [ -n "$(val "$x")" ] || bad=1; done; ok $bad "no full public address in the report" "write only the first two parts, like 49.36.x.x"
  filled "Laptop and phone on the same Wi-Fi share one public address, because" "Does the shop's database server need a public address, and why"; ok $? "two answers about addresses" "fill the lines in report.md"
  filled "The hardest part today" "One question I still have"; ok $? "two lines for your mentor" "last part of report.md"
  echo "$good of $all done"
  if [ "$good" = "$all" ]; then echo "Finished. Now send your work to GitHub."; else echo "Fix the lines above and run the check again."; fi
}

if [ "$1" = check ]; then check | tee check.txt; else build; fi