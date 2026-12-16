# libmysyslog-daemon

Из каталога libmysyslog-daemon в дереве проекта выполните make all для сборки в ../build, make deb для упаковки в ../packages или make clean для очистки модуля. Требуются GCC, GNU Make и dpkg-dev. Общая установка описана в корневом README.md.

После установки выполните sudo systemctl enable --now mysyslog-daemon. В /etc/mysyslog/mysyslog.cfg укажите отдельными строками path=/var/log/mysyslog/events.log, driver=text и format=text. Для JSON смените оба text на json. Примените sudo systemctl reload mysyslog-daemon. SIGTERM и SIGINT завершают работу. Для проверки без systemd передайте путь к своему конфигу первым аргументом.
