#!/bin/sh
# Παίζει όλο το κεφάλαιο αυτόματα σε headless Chrome (Linux και Windows εντολές + έλεγχοι λαθών).
# Χρήση: ./test.sh      → PASS/FAIL, κάθε βήμα με τον χρόνο του (σε αποτυχία: τι έγινε μέχρι εκεί)
#        ./test.sh -v   → και όλα τα γεγονότα κάθε βήματος (διάλογοι, τερματικό, δωμάτια), με χρόνο
# Κωδικός εξόδου: 0 = όλα καλά, 1 = κάτι απέτυχε, 2 = δεν βγήκε αποτέλεσμα.
cd "$(dirname "$0")" || exit 2
q=test; [ "$1" = "-v" ] && q='test&v'
t0=$(date +%s%N)
out=$(google-chrome --headless=new --disable-gpu --virtual-time-budget=120000 --dump-dom "file://$PWD/index.html?$q" 2>/dev/null)
t1=$(date +%s%N)
res=$(printf '%s' "$out" | tr '\n' '\001' | sed -n 's/.*<pre id="testOut"[^>]*>\([^<]*\)<\/pre>.*/\1/p' | tr '\001' '\n' | sed 's/&gt;/>/g;s/&lt;/</g;s/&quot;/"/g;s/&amp;/\&/g')
if [ -z "$res" ]; then echo "Δεν βγήκε αποτέλεσμα (κόλλησε ή άργησε το τεστ)."; exit 2; fi
printf '%s\n' "$res"
echo "Πραγματικός χρόνος (μαζί με το άνοιγμα του Chrome): $(( (t1 - t0) / 1000000 )) ms"
case "$res" in PASS*) exit 0 ;; *) exit 1 ;; esac
