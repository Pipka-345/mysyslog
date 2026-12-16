MODULES = libmysyslog libmysyslog-text libmysyslog-json libmysyslog-client libmysyslog-daemon
.PHONY: all $(MODULES) clean deb repo test
all: $(MODULES)
libmysyslog-client libmysyslog-daemon: libmysyslog
$(MODULES):
	$(MAKE) -C $@ all
clean:
	rm -rf build packages repo
deb: all
	set -e; for m in $(MODULES) mysyslog-meta; do bash package.sh $$m; done
repo: deb
	rm -rf repo
	mkdir repo
	cp packages/*.deb repo/
	cd repo && dpkg-scanpackages . /dev/null > Packages && gzip -kn Packages
test: all
	bash test.sh
