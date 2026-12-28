.PHONY: build install update run test check doctor check-user

build: check-user
	bash scripts/build-local-app.sh

install: check-user
	bash scripts/build-local-app.sh --install

# Builds the latest GitHub release from source and replaces the installed app.
update: check-user
	python3 scripts/update_local.py

run: check-user
	bash scripts/build-local-app.sh --run

test: check-user
	python3 -m unittest discover -s scripts/tests
	swift test --package-path Packages/LabelCore
ifeq ($(shell uname -s),Darwin)
	swift test --package-path Packages/LabelMac
endif

# The CI script already runs Python preflight and tests via the accelerator.
check: check-user
	bash scripts/ci-swift.sh

doctor:
	bash scripts/host-preflight.sh

check-user:
	@test "$$(id -u)" != 0 && test -z "$$SUDO_UID" || { echo 'Run make without sudo.' >&2; exit 1; }
