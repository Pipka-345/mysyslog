# mysyslog — практические работы по ОС

## 1. Пользователи и процессы

В Linux с Bash 4.2+, util-linux, procps и getent выполните из корня проекта

```bash
bash bash/info.sh -h
bash bash/info.sh --users
bash bash/info.sh -p
bash bash/info.sh -up -l result.log -e errors.log
bash bash/info.sh -u --errors errors.log --log /нет/каталога/out
cat errors.log
```

Ключи -l и -e перезаписывают файлы. Указывайте разные пути. Запуск от root не требуется.

## 2. Сборка на сервере Astra Linux SE 1.8

Собирайте на той же версии ОС и архитектуре, что и у клиента. Скачайте проект командой git clone https://github.com/Pipka-345/mysyslog.git и перейдите в каталог mysyslog.

```bash
sudo apt update
sudo apt install build-essential dpkg-dev python3 git
make clean
make
make test
make repo
ls repo
hostname -I
python3 -m http.server 8080 --directory repo
```

Оставьте сервер в работе до окончания установки. Виртуальные машины должны видеть друг друга в одной изолированной учебной сети. Публикуется только каталог repo. Для постоянного репозитория нужны веб-сервер и подпись индекса.

Цели make совпадают с именами пяти каталогов libmysyslog*. Команда make deb собирает пять модулей и метапакет. В каждом каталоге есть readme.md. Для добавления драйвера расширьте enum output_type, таблицу plugins, проверку диапазона и разбор имени. Экспортируйте render из новой библиотеки и добавьте её в сборку и зависимости.

## 3. Клиент Astra Linux

Подставьте адрес сервера из hostname -I. Параметр trusted=yes отключает проверку подписи для этого источника. Используйте его только в изолированной лабораторной сети с доверенным сервером.

```bash
read -rp 'IPv4 сервера: ' SERVER
echo "deb [trusted=yes] http://$SERVER:8080/ ./" | sudo tee /etc/apt/sources.list.d/mysyslog.list
sudo apt update
apt-cache policy mysyslog-meta
sudo apt install mysyslog-meta
dpkg -l '*mysyslog*'
mysyslog-client -m 'Проверка' -l ERROR -d text -f text -p "$HOME/demo.log"
mysyslog-client -m 'Событие' -l WARN -d json -f json -p "$HOME/demo.jsonl"
tail -1 "$HOME/demo.log"
tail -1 "$HOME/demo.jsonl" | python3 -m json.tool
sudo systemctl enable --now mysyslog-daemon
systemctl is-enabled mysyslog-daemon
systemctl status mysyslog-daemon --no-pager
sleep 10
sudo tail /var/log/mysyslog/events.log
```

Для смены формата выполните

```bash
printf '%s\n' path=/var/log/mysyslog/events.jsonl driver=json format=json | sudo tee /etc/mysyslog/mysyslog.cfg
sudo systemctl reload mysyslog-daemon
sleep 3
sudo tail -1 /var/log/mysyslog/events.jsonl
sudo systemctl stop mysyslog-daemon
systemctl is-active mysyslog-daemon
sudo systemctl start mysyslog-daemon
sudo journalctl -u mysyslog-daemon -n 15 --no-pager
```

После перезагрузки клиента повторите systemctl is-active mysyslog-daemon и проверьте новые строки. Если сервер выключен, отключите источник командой sudo mv /etc/apt/sources.list.d/mysyslog.list /etc/apt/sources.list.d/mysyslog.list.disabled.

## Материалы задания

- [Стиль GNU C](https://www.gnu.org/prep/standards/html_node/Writing-C.html)
- [Динамическая загрузка](https://github.com/skuhl/sys-prog-examples/tree/master/linking-types-example)
- [Makefile](https://github.com/skuhl/sys-prog-examples/blob/master/make-example/Makefile)
- [getopt](https://gist.github.com/thaim/7895785)
- [Демон](https://github.com/jirihnidek/daemon)
- [Простой журнал](https://gist.github.com/fclairamb/7441750) и [json-c](https://github.com/briandowns/struCtured-logger)
- [Пакеты](https://github.com/gl0v4nnl/Deb-package-simple-example) и [репозиторий Astra Linux](https://wiki.astralinux.ru/pages/viewpage.action?pageId=61575159)
