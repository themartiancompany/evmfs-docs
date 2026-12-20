# SPDX-License-Identifier: AGPL-3.0

#    -----------------------------------------------------
#    Copyright © 2024, 2025, 2026  Pellegrino Prevete
#
#    All rights reserved
#    -----------------------------------------------------
#
#    This program is free software: you can redistribute
#    it and/or modify it under the terms of the
#    GNU Affero General Public License as published by
#    the Free Software Foundation, either version 3 of
#    the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it
#    will be useful, but WITHOUT ANY WARRANTY;
#    without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#    See the GNU Affero General Public License for
#    more details.
#
#    You should have received a copy of the
#    GNU Affero General Public License
#    along with this program.
#    If not, see <https://www.gnu.org/licenses/>.

SHELL ?= bash
_VERSION ?= 0.0.25
_PROJECT=evmfs
_DATA_TYPE ?= docs
_GHPAGES_CUSTOM_DOMAIN ?= true
_DOMAIN_ROOT ?= humaninstrumentalityproject.org
_DOMAIN ?= $(_PROJECT).$(_DATA_TYPE).$(_DOMAIN_ROOT)
_DATA_DOMAIN ?= $(_PROJECT).data.$(_DOMAIN_ROOT)
_GITHUB_NS ?= themartiancompany
_GHPAGES_HTTP_URL ?= https://$(_GITHUB_NS).github.io/$(_PROJECT)-$(_DATA_TYPE)
_GHPAGES_DATA_HTTP_URL ?= https://$(_GITHUB_NS).github.io/$(_PROJECT)-data
_HTTP_URL ?= https://$(_DOMAIN)
_DATA_HTTP_URL ?= https://$(_DATA_DOMAIN)
HTML_GENERATOR ?= pandoc
PREFIX ?= /usr/local
DOC_DIR=$(DESTDIR)$(PREFIX)/share/doc/$(_PROJECT)
DATA_DIR=$(DESTDIR)$(PREFIX)/share/$(_PROJECT)
MAN_DIR?=$(DESTDIR)$(PREFIX)/share/man
BUILD_DIR=build

DOCS_MD_FILES=\
  $(wildcard \
      *.md)

DOCS_RST_FILES=\
  $(wildcard \
      *.rst)

_INSTALL_FILE=\
  install \
    -vDm644
_INSTALL_EXE=\
  install \
    -vDm755
_INSTALL_DIR=\
  install \
    -vdm755

all: build-doc

install: install-doc install-man

build-doc:

	mkdir \
	  -p \
	  "$(BUILD_DIR)"
	sed \
	  "s/insert.version.here/$(_VERSION)/g" \
	  "variables.rst" > \
	  "$(BUILD_DIR)/variables.rst"; \
	_HTTP_URL="$(_HTTP_URL)"; \
	_DATA_HTTP_URL="$(_DATA_HTTP_URL)"; \
	if [[ "$(_GHPAGES_CUSTOM_DOMAIN)" == "false" ]]; then \
	  _HTTP_URL="$(_GHPAGES_HTTP_URL)"; \
	  _DATA_HTTP_URL="$(_GHPAGES_DATA_HTTP_URL)"; \
	fi; \
	sed \
	  "s|insert.domain.here|$${_HTTP_URL}|g" \
	  -i \
	  "$(BUILD_DIR)/variables.rst"; \
	sed \
	  "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	  -i \
	  "$(BUILD_DIR)/variables.rst"; \
	cp \
	  -r \
	  "COPYING" \
	  "media" \
	  $(DOCS_MD_FILES) \
	  $(DOCS_RST_FILES) \
	  *".html" \
	  *".tags" \
	  "$(BUILD_DIR)"; \
	for _file in "favicon.html" \
	             *"tags.html"; do \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "$(BUILD_DIR)/$${_file}"; \
	  sed \
	    "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	    -i \
	    "$(BUILD_DIR)/$${_file}"; \
	done; \
	make \
	  build-md-pandoc; \
	make \
	  build-rst-pandoc

build-md-docutils:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(DOCS_MD_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  sed \
	    "s/.md)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  sed \
	    "s/.rst)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.md}.html"; \
	done

build-md-pandoc:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(DOCS_MD_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  sed \
	    "s/.md)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  sed \
	    "s/.rst)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  cat \
	    "$${PWD}/$${_file%.md}.tags" \
	    "$${PWD}/$${_file}" > \
	    "$${PWD}/$${_file%.md}.web.md"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file%.md}.web.md" \
	    -H \
	      "$${PWD}/$${_file%.md}.tags.html" \
	    -H \
	      "dark-mode.html" \
	    -H \
	      "favicon.html" \
	    -V \
	      title:"" \
	    -o \
	      "$${PWD}/$${_file%.md}.html"; \
	done

build-rst-docutils:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(DOCS_RST_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.rst}.html"; \
	done

build-rst-pandoc:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(DOCS_RST_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.rst}.html"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file}" \
	    -H \
	      "$${PWD}/$${_file%.rst}.tags.html" \
	    -H \
	      "dark-mode.html" \
	    -H \
	      "favicon.html" \
	    -o \
	      "$${PWD}/$${_file%.rst}.html"; \
	done

build-gh-pages:

	ls \
	  -lsh
	git \
	  clone \
	    "https://github.com/$(_GITHUB_NS)/$(_PROJECT)-$(_DATA_TYPE)" \
	    --branch \
	      "gh-pages" \
	    "$(BUILD_DIR)" || \
	true; \
	git \
	  init \
	    "$(BUILD_DIR)" \
	    --initial-branch \
	      "gh-pages" || \
	true; \
	git \
	  -C \
	    "$(BUILD_DIR)" \
	  remote \
	    add \
	      "origin" \
	      "github:$(_GITHUB_NS)/$(_PROJECT)-$(_DATA_TYPE)" || \
	true; \
	git \
	  -C \
	    "$(BUILD_DIR)" \
	  pull \
	    "origin" \
	      "gh-pages" || \
	true; \
	make \
	  build-doc; \
	cd \
	  "$(BUILD_DIR)"; \
	cp \
	  "README.html" \
	  "index.html"; \
	rm \
	  -vf \
	  "$${PWD}/"*.md \
	  "$${PWD}/"*.tags.html \
	  "$${PWD}/"*.rst; \
	git \
	  add \
	    *".html" \
	    "media" \
	    "COPYING"; \
	git \
 	  commit \
	    -a \
	    -S \
	    -m \
	    "Build HTML documentation." || \
	true

install-doc:

	$(INSTALL_FILE) \
	  "README.md" \
	  -t \
	  $(DOC_DIR)/README.man.md

install-man:

	$(_INSTALL_DIR) \
	  "$(MAN_DIR)/man1"
	if [[ ! -e "$(BUILD_DIR)" ]]; then \
	  make \
	    build-man; \
	fi
	for _file in $(MAN_FILES); do \
          $(_INSTALL_FILE) \
	    "$${PWD}/$(BUILD_DIR)/$${_file%.rst}" \
	    "$(MAN_DIR)/man1/$${_file%.rst}"; \
	done

publish: publish-gh-pages

publish-gh-pages:

	make \
	  "build-gh-pages"; \
	cd \
	  "$(BUILD_DIR)"; \
	git \
	  push \
	    "origin" \
	    "gh-pages" \
	    --force || \
	true

uninstall: uninstall-man

uninstall-man:

	for _file in $(MAN_FILES); do \
	  rm \
	    -vrf \
	    "$(MAN_DIR)/man1/$${_file%.rst}"; \
	done

.PHONY: build-man build-md-docutils build-md-pandoc build-rst-docutils build-rst-pandoc build-gh-pages install install-doc install-man publish publish-gh-pages uninstall uninstall-man
