NVIM_BIN ?= nvim
ROOT := $(CURDIR)
TEST_ROOT := $(ROOT)/.nvim-test
XDG_CONFIG_HOME := $(TEST_ROOT)/config
XDG_DATA_HOME := $(TEST_ROOT)/data
XDG_STATE_HOME := $(TEST_ROOT)/state
XDG_CACHE_HOME := $(TEST_ROOT)/cache
SNACKS_RTP := $(XDG_DATA_HOME)/site/pack/vendor/start/snacks.nvim
NVIM_APPNAME := nvim
TEST_INIT_DIR := $(XDG_CONFIG_HOME)/$(NVIM_APPNAME)
TEST_INIT := $(TEST_INIT_DIR)/init.lua

.PHONY: prepare-test-env nvim headless-check test clean-nvim-state

prepare-test-env:
	mkdir -p "$(TEST_INIT_DIR)" "$(XDG_DATA_HOME)" "$(XDG_STATE_HOME)" "$(XDG_CACHE_HOME)"
	cp "$(ROOT)/dev/test_init.lua" "$(TEST_INIT)"

.SILENT:
nvim: prepare-test-env
	XDG_CONFIG_HOME="$(XDG_CONFIG_HOME)" \
	XDG_DATA_HOME="$(XDG_DATA_HOME)" \
	XDG_STATE_HOME="$(XDG_STATE_HOME)" \
	XDG_CACHE_HOME="$(XDG_CACHE_HOME)" \
	DRILL_ROOT="$(ROOT)" \
	DRILL_SNACKS_RTP="$(SNACKS_RTP)" \
	"$(NVIM_BIN)" --noplugin -u "$(TEST_INIT)" -i NONE

headless-check:
	mkdir -p "$(XDG_CONFIG_HOME)" "$(XDG_DATA_HOME)" "$(XDG_STATE_HOME)" "$(XDG_CACHE_HOME)"
	XDG_CONFIG_HOME="$(XDG_CONFIG_HOME)" \
	XDG_DATA_HOME="$(XDG_DATA_HOME)" \
	XDG_STATE_HOME="$(XDG_STATE_HOME)" \
	XDG_CACHE_HOME="$(XDG_CACHE_HOME)" \
	"$(NVIM_BIN)" --headless -u NONE -i NONE \
		--cmd "set runtimepath^=$(ROOT)" \
		--cmd "if isdirectory('$(SNACKS_RTP)') | let &runtimepath .= ',$(SNACKS_RTP)' | endif" \
		--cmd "set shada=" \
		--cmd "lua require('drill').setup()" \
		+qall

test: prepare-test-env
	XDG_CONFIG_HOME="$(XDG_CONFIG_HOME)" \
	XDG_DATA_HOME="$(XDG_DATA_HOME)" \
	XDG_STATE_HOME="$(XDG_STATE_HOME)" \
	XDG_CACHE_HOME="$(XDG_CACHE_HOME)" \
	"$(NVIM_BIN)" --headless -u NONE -i NONE \
		--cmd "set runtimepath^=$(ROOT)" \
		--cmd "set runtimepath+=$(ROOT)/deps/plenary.nvim" \
		--cmd "set shada=" \
		--cmd "runtime plugin/plenary.vim" \
		-c "PlenaryBustedDirectory $(ROOT)/tests/plenary { minimal_init = '$(ROOT)/tests/minimal_init.lua' }" \
		+qall

clean-nvim-state:
	rm -rf "$(TEST_ROOT)"
