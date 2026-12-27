#!/bin/sh
set -eu

usage() {
    echo 'Usage: ./play.sh {starwars|shining} or ./play.sh {fire|plasma} [seconds]' >&2
    exit 2
}

case ${1-} in
    starwars|shining)
        [ "$#" -eq 1 ] || usage
        sql="CALL play_$1();" ;;
    fire|plasma)
        [ "$#" -le 2 ] || usage
        seconds=${2-120}
        case $seconds in ''|*[!0-9]*|0*|?????*) usage ;; esac
        sql="CALL ${1}_for($seconds);" ;;
    *) usage ;;
esac

CDPATH='' cd -P "$(dirname "$0")"
docker compose up -d --wait db >&2
if [ -t 1 ]; then
    trap 'printf "\033[0m\033[?25h\n"' 0
    printf '\033[?25l'
fi
printf '%s\n' "$sql" | docker compose exec -T db sh /client.sh -BNr --quick --unbuffered
