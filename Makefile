.PHONY: check dry-run install

check:
	./tests/smoke.sh

dry-run:
	./install.sh --all --dry-run

install:
	./install.sh --all
