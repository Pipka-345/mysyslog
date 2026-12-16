#!/usr/bin/env bash
set -o pipefail
export LC_ALL=C
help_info() {
cat <<'HELP'
info.sh [параметры]
-u, --users          пользователи и домашние каталоги по алфавиту
-p, --processes      PID и имя процесса в порядке PID
-h, --help           показать справку и завершить работу
-l, --log PATH       перезаписать файл результата
-e, --errors PATH    перезаписать файл ошибок
HELP
}
fail() { printf 'Ошибка: %s\n' "$*" >&2; exit 1; }
users() { getent passwd | cut -d: -f1,6 | sort -t: -k1,1 | tr ':' '\t'; }
processes() { ps -eo pid,comm --sort=pid; }
check_path() {
    local dir
    dir=$(dirname -- "$1") || fail "Путь $1"
    if [[ -e $1 ]]; then
        [[ -f $1 && -w $1 ]] || fail "Нет доступа к обычному файлу $1"
    else
        [[ -n $1 && $1 != */ && -d $dir && -w $dir && -x $dir ]] || fail "Нельзя создать $1"
    fi
}
errors() { check_path "$1"; exec 2>"$1" || fail "Не открыть $1"; }
log_output() { check_path "$1"; exec >"$1" || fail "Не открыть $1"; }
tmp=$(mktemp) || fail "mktemp"
trap 'rm -f -- "$tmp"' EXIT
args=$(getopt -s bash -o uphl:e: -l users,processes,help,log:,errors: -- "$@" 2>"$tmp")
status=$?
diagnostic=$(<"$tmp")
((status <= 1)) || fail "$diagnostic"
eval set -- "$args"
actions=()
while (($#)); do
    case $1 in
        -u|--users) actions+=(users);;
        -p|--processes) actions+=(processes);;
        -h|--help) show=1;;
        -l|--log) out=$2; shift;;
        -e|--errors) err=$2; shift;;
        --) shift; break;;
        *) fail "Неверные параметры";;
    esac
    shift
done
[[ ! -v err ]] || errors "$err"
((status == 0)) || fail "$diagnostic"
(($# == 0)) || fail "Лишний аргумент $1"
if [[ -v out ]]; then
    [[ ! -v err || ! $out -ef $err ]] || fail "Файлы должны различаться"
    log_output "$out"
fi
if [[ -v show ]] || ((${#actions[@]} == 0)); then help_info; exit; fi
for action in "${actions[@]}"; do
    "$action" 2> >(sed "s/^/$action: /" >&2) || fail "Сбой $action"
done
