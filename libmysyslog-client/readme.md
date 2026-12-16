# libmysyslog-client

Из каталога libmysyslog-client в дереве проекта выполните make all для сборки в ../build, make deb для упаковки в ../packages или make clean для очистки модуля. Требуются GCC, GNU Make и dpkg-dev. Общая установка описана в корневом README.md.

После установки выполните

    mysyslog-client -m test -p /tmp/test.log -l INFO -d text -f text

-m и -p обязательны. Уровни DEBUG, INFO, WARN, ERROR, CRITICAL. По умолчанию INFO и text. Для JSON задайте -d json -f json.
