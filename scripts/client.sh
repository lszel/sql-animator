#!/bin/sh
set -eu
export MYSQL_PWD="${MARIADB_PASSWORD:-$(cat /var/lib/mysql/.animator-password)}"
exec mariadb --default-character-set=utf8mb4 -u animator "$@" animator
