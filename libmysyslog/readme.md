# libmysyslog

Из каталога libmysyslog в дереве проекта выполните make all для сборки в ../build, make deb для упаковки в ../packages или make clean для очистки модуля. Требуются GCC, GNU Make и dpkg-dev. Общая установка описана в корневом README.md.

Подключите #include <mysyslog.h> и соберите программу с -lmysyslog. Вызов mysyslog ("Test", INFO, TEXT, TEXT, "/tmp/test.log") возвращает 0 при успехе и -1 при ошибке. Установите нужный плагин. Для JSON передайте JSON в оба поля.
