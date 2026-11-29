# CI calls the shared rust-ci.yml and runs shellcheck; "make ci" runs the
# same checks locally.

CARGO ?= cargo

.PHONY: all build hooks ci fmt fmt-check clippy test shellcheck web-deps test-web screenshots

all: build

build:
	$(CARGO) build --workspace --all-targets

# Use the repository's git hooks, once per clone: commit-msg refuses a
# message crediting an AI assistant (AGENTS.md).
hooks:
	git config core.hooksPath .githooks

ci: fmt-check clippy test shellcheck

fmt:
	$(CARGO) fmt --all

fmt-check:
	$(CARGO) fmt --all -- --check

clippy:
	$(CARGO) clippy --workspace --all-targets --all-features -- -D warnings

test:
	$(CARGO) test --workspace

SHELL_SCRIPTS := .githooks/commit-msg packaging/debian/postinst \
	packaging/debian/postrm tools/capture-fixtures tools/with-web

shellcheck:
	shellcheck $(SHELL_SCRIPTS)

WEB_TESTS := crates/chronymon-web/tests/browser

# Playwright and its Chromium into the test directory, once, for running
# the browser tests natively.  Without Node, test-web runs them in
# Playwright's container instead and needs none of this.
web-deps:
	cd $(WEB_TESTS) && npm ci --no-fund --no-audit && npm run install-browser

# The web pages in a browser: the real server, serving a synthetic
# database and none.  See tools/with-web.
test-web:
	tools/with-web npx playwright test

# The README's screenshots, of the synthetic database, into docs/images.
screenshots:
	tools/with-web node screenshots.mjs
