#!/bin/bash
set -euo pipefail
tmp=$(mktemp -d)
pid=
trap 'if [[ $pid ]]; then kill "$pid" || true; fi; rm -rf "$tmp"' EXIT
export LD_LIBRARY_PATH=${LIBDIR:-$PWD/build}
bin=${BINDIR:-$PWD/build}
bash bash/info.sh --users --log "$tmp/user list"
LC_ALL=C sort -c -k1,1 "$tmp/user list"
bash bash/info.sh -p | tail -n +2 | sort -nc
bash bash/info.sh -h | grep -q users
if bash bash/info.sh -u -l "$tmp" -e "$tmp/error"; then exit 1; fi
grep Ошибка "$tmp/error"
if bash bash/info.sh --errors "$tmp/error" --bad; then exit 1; fi
grep getopt "$tmp/error"
echo 'Bash OK'
"$bin/mysyslog-client" -m 'Проверка' -p "$tmp/text" -l ERROR
grep ' ERROR mysyslog-client Проверка' "$tmp/text"
if "$bin/mysyslog-client" -d json -f text -m x -p "$tmp/text"; then exit 1; fi
"$bin/mysyslog-client" -m $'Тест "JSON"\n\\' -p "$tmp/json" -d json -f json -l WARN
cat "$tmp/json"
python3 - "$tmp/json" <<'PY'
import json,sys
x=json.load(open(sys.argv[1]))
assert x['message']=='Тест "JSON"\n\\' and x['log_level']=='WARN'
PY
sed "1cpath=$tmp/events" libmysyslog-daemon/mysyslog.cfg > "$tmp/cfg"
"$bin/mysyslog-daemon" "$tmp/cfg" &
pid=$!
sleep 9
cat "$tmp/events"
for level in DEBUG INFO WARN ERROR CRITICAL; do grep -q " $level " "$tmp/events"; done
printf 'path=%s/new\ndriver=json\nformat=json\n' "$tmp" > "$tmp/cfg"
kill -HUP "$pid"
sleep 1
kill -TERM "$pid"
wait "$pid"
pid=
head -1 "$tmp/new" | python3 -m json.tool
echo 'Client, daemon, SIGHUP, SIGTERM OK'
