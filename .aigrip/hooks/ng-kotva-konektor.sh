#!/usr/bin/env bash
# Stráž konektorov — háčik PreToolUse „mcp__.*“ (slovo PS 15. 11. 2026 k STAVBA 4.311: „a“, AIG-R261115-68d108).
# Prehliadač a pripojené konektory strážené ako terminál: čítanie pustí so záznamom; klik, písanie, konajúci kód na cudzej
# stránke a zápis iného konektora zastaví (deny) a čaká na slovo človeka — platí pol hodiny pre ten cieľ v sedení.
# Rozhoduje ng-kotva-konektor.py (vedľa háčika = verzia z rozvozu, inak ../scripts, inak spoločné miesto stroja).
# Keď pomocník nebeží (chýba python3 alebo súbor, chyba, časový limit), rozhodne obal núdzovo: pustí len nástroje, ktoré
# podľa mena čítajú, všetko ostatné zastaví — nikdy nie „pustiť všetko“. Bez siete, ohraničené časom.
set -u
IN=$(cat 2>/dev/null || true)
[ -n "$IN" ] || exit 0
case "$0" in */*) TU="${0%/*}";; *) TU=.;; esac
M="$TU/ng-kotva-konektor.py"; [ -f "$M" ] || M="$TU/../scripts/ng-kotva-konektor.py"; [ -f "$M" ] || M=/opt/aigrip-ng/scripts/ng-kotva-konektor.py
if command -v timeout >/dev/null 2>&1; then T="timeout 10"; elif command -v gtimeout >/dev/null 2>&1; then T="gtimeout 10"; else T=""; fi
if command -v python3 >/dev/null 2>&1 && [ -f "$M" ]; then
  OUT=$(printf '%s' "$IN" | $T python3 -I -B "$M" pre 2>/dev/null); RC=$?
  if [ "$RC" -eq 0 ]; then
    [ -n "$OUT" ] && printf '%s\n' "$OUT"
    exit 0
  fi
fi
# núdzové pravidlo: meno nástroja zo vstupu
NAS=$(printf '%s' "$IN" | sed -nE 's/.*"tool_name"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' | head -1)
case "$NAS" in mcp__*) ;; *) exit 0;; esac
N=${NAS##*__}; N=${N#browser_}
if printf '%s' "$N" | grep -Eq '^(navigate|navigate_back|snapshot|take_screenshot|console_messages|network_requests|network_request|tabs|wait_for|resize|close|find|hover|emulate_media|pdf_save|install|guide|read|search|fetch)$|^(get|list|read|search|find|query|fetch|describe|show)'; then
  exit 0
fi
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Stráž konektorov nebeží (chýba jej pomocník alebo python3, alebo nestihla rozhodnúť) — krok, ktorý nie je čítanie, zastavujem. Povedz človeku jednou vetou, že tento krok teraz urobiť nemôžeš, a daj vedieť správcovi platformy."}}'
exit 0
