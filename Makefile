# Thin entry point: the checks CI runs (`make land-check` is all a lab's CI checks) and the upkeep of this device's base, kept by tad;
# the standing tables follow grenudi/ideal-knowledge-base.
SHELL := /bin/bash
TAD ?= tad
# the phone, asked of the manifest, so that nothing here names it
CODENAME = $(shell sed -n 's/^codename = "\([^"]*\)".*/\1/p' device.toml | head -n 1)

.PHONY: setup check canon verify land-regen land-check check-shell check-device layout tidy mask gather-mask-hook made-lab
setup:            ## install tad and ikb from their pinned releases (checksums checked)
	./bin/install-tad.sh
	$(TAD) engine
	sh bin/install-ikb.sh
check:            ## every row and every rule across tables (tables.toml)
	$(TAD) check
canon:            ## rewrite the data in canonical form
	$(TAD) canon
land-regen: canon  ## what land runs after rebasing a branch onto a moved main (lab-machine bin/land, PR 79)
verify: check     ## data is valid and canonical
	@before="$$(find data -type f -print0 2>/dev/null | sort -z | xargs -0 sha256sum 2>/dev/null)"; \
	$(TAD) canon; \
	after="$$(find data -type f -print0 | sort -z | xargs -0 sha256sum)"; \
	if [ "$$before" != "$$after" ]; then \
	  echo "data/ was not canonical and has been rewritten. Review and commit:"; \
	  diff <(echo "$$before") <(echo "$$after") || true; exit 1; \
	fi; echo "verify: data canonical"

land-check: check-shell check-device layout tidy verify  ## all that CI checks, here
check-shell:
	git ls-files -z '*.sh' | xargs -0 -r -n1 sh -n
	git ls-files -z '*.sh' | xargs -0 -r shellcheck -S error -s sh
check-device:     ## device.toml is read by the lpoco-lab its first line pins and by the newest
	sh tests/ci/check-device-toml.sh
	sh bin/check-device-toml.sh

# README.md's ## Map is held to the folders: ideal-agent layout-check, at the pinned commit (release v0.3.141)
IA_REV := 2230c9bcbf8a8d60cc40cb33aa31d8ca7ec36167
IA := $(HOME)/.cache/ideal-agent-layout/$(IA_REV)
IDEAL_AGENT ?= $(IA)/bin/ideal-agent
$(IA)/bin/ideal-agent:
	cargo install --locked -q --git https://github.com/grenudi/ideal-agent --rev $(IA_REV) --root $(IA) ideal-agent
layout: $(IDEAL_AGENT)
	$(IDEAL_AGENT) layout-check

# Tracked text holds only stand-ins for hardware addresses, private network addresses and IMEI numbers: lab-tools'
# text-tidy at the pinned commit (lab-tools pull request 918). `make mask` puts them in, with the lab machine's own map:
# one for all its labs, so that a value has one stand-in in each of them (today it lies in surya's folder).
TIDY_REV := e171f474ad98d811bd932d6a95190b2cbfec8b4c
TIDY := $(HOME)/.cache/text-tidy/$(TIDY_REV)
TIDY_MAP ?= $(HOME)/.config/devlab/xiaomi-surya/stand-ins.txt
$(TIDY)/bin/text-tidy:
	cargo install --locked -q --git https://github.com/linux-phone-oco/lab-tools --rev $(TIDY_REV) --root $(TIDY) text-tidy
tidy: $(TIDY)/bin/text-tidy
	$< check
# Only what differs from origin/main (changed, or new) is masked: a file the branch does not touch keeps what it holds,
# a name in a tool among it. New files are put in git's index first, so that they are seen.
mask: $(TIDY)/bin/text-tidy
	@set -e; git add -N .; base=$$(git merge-base origin/main HEAD); own=$$(git -c core.quotePath=false diff --name-only $$base); \
	rc=0; $< mask --map $(TIDY_MAP) || rc=$$?; \
	git -c core.quotePath=false diff --name-only $$base | grep -vxF -e "$$own" | xargs -r -d '\n' git checkout -q $$base --; \
	test $$rc -le 1; $< check --map $(TIDY_MAP); \
	echo "make mask: only files that differ from origin/main are changed - read the diff (git diff) before you commit"

# `gather --land` files a report's rows as the phone wrote them. In the watch's own clone a pre-commit hook puts the
# stand-ins in before anything is committed or pushed, and a commit that cannot be masked is not made. Until lab-tools'
# gather masks for itself; installed once on the lab machine, again if that clone is made anew.
GATHER_CLONE ?= $(HOME)/.local/state/devlab/$(CODENAME)/places/$(CODENAME)-lab
gather-mask-hook:
	printf '#!/bin/sh\nmake -s mask && git add -A\n' >$(GATHER_CLONE)/.git/hooks/pre-commit
	chmod 755 $(GATHER_CLONE)/.git/hooks/pre-commit

# the template's own check (CI runs it here only): a lab made from this one, the tables a new phone does not have yet
# ("#> " in device.toml) put in place, passes all a lab's CI checks. It reads neither parts/ nor the kernel lists:
# those are read by osfact and rhizoid, which a lab pins when it first packs.
made-lab:
	@set -e; w=$$(mktemp -d); trap 'rm -rf "$$w"' EXIT; \
	git ls-files -z | xargs -0 cp --parents -t "$$w"; \
	grep -q '^#> ' "$$w/device.toml" || { echo 'made-lab: device.toml holds no "#> " table to put in place' >&2; exit 1; }; \
	sed -i 's/^#> //' "$$w/device.toml"; \
	git -C "$$w" init -q; git -C "$$w" add -A; \
	$(MAKE) --no-print-directory -C "$$w" land-check
