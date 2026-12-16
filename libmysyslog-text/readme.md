# libmysyslog-text

Из каталога libmysyslog-text в дереве проекта выполните make all для сборки в ../build, make deb для упаковки в ../packages или make clean для очистки модуля. Требуются GCC, GNU Make и dpkg-dev. Общая установка описана в корневом README.md.

Плагин выводит UNIX-время, уровень, процесс и сообщение через пробел. Переносы заменяются пробелами. Пример после установки клиентского пакета

    mysyslog-client -d text -f text -m test -p /tmp/test.log
