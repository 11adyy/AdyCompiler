UNAME_S ?= $(shell uname -s)
ifneq ($(filter default undefined,$(origin CC)),)
CC := $(if $(filter Darwin,$(UNAME_S)),gcc-14,gcc)
endif

AR 							  ?= ar
PYTHON 						  ?= python3
RM 							  ?= rm -f
MKDIR_P 					  ?= mkdir -p
INSTALL 					  ?= install

PREFIX 					      ?= /usr/local
DESTDIR 				      ?=
BINDIR 					      ?= $(PREFIX)/bin
LIBDIR 					      ?= $(PREFIX)/lib
DATADIR 				      ?= $(PREFIX)/share
CCClibDIR 				      ?= $(DATADIR)/apl/include
APLRUNTIMEDIR 			      ?= $(LIBDIR)/apl
DOCDIR 					      ?= $(DATADIR)/doc/cpl
BASH_COMPLETION_DIR 	      ?= $(DATADIR)/bash-completion/completions
ZSH_COMPLETION_DIR 		      ?= $(DATADIR)/zsh/site-functions
FISH_COMPLETION_DIR 	      ?= $(DATADIR)/fish/vendor_completions.d
VERSION 				      ?= 4.1_X

BUILD 					      ?= debug
AVAILABLE_MEMORY 		      ?= 67108864
LOGS 					      ?=
PRINT_PARSE 			      ?= 1
ENABLE_Z3 				      ?= auto
CPL_DISABLE_X86_64_GNU_NASM   ?= 0
CPL_DISABLE_X86_64_MACHO_NASM ?= 0
CPL_DISABLE_I386_GNU_NASM     ?= 0
INPUT 					      ?= examples/print.apl
UTEST_BASE 				      ?= code_utesting/exec/raw
UTEST_PROD				      ?= code_utesting/exec/prod
STD_UTEST 				      ?= std_utesting
TEST_OUTPUT_DIR               ?= bin
RUNTIME_TESTS                 ?= tests/runtime_tests
RUNTIME_TEST_OUTPUT           ?= tests/$(TEST_OUTPUT_DIR)/runtime_tests
CCClib_SRC_DIR 		          ?= CCClib
VSCODE_DIR 				      ?= vscode
VSCODE_DOCKER_IMAGE 	      ?= apl-extension
VSCODE_ABS_DIR 		          := $(abspath $(VSCODE_DIR))
VSCODE_OUTPUT_DIR 		      ?= $(VSCODE_ABS_DIR)/output
DOCS_BACKEND_BUILD_DIR 	      ?= docs/back/.build
DOCS_BACKEND_PLATFORM 	      ?= ../$(DOCS_BACKEND_BUILD_DIR)
DOCS_BACKEND_COMPILER 	      ?= $(DOCS_BACKEND_BUILD_DIR)/aplc
DOCS_BACKEND_OUTPUT 	      ?= docs/back/apl_docs_backend

ifeq ($(UNAME_S),Darwin)
	RUN_ARGS ?= 				\
		--arch x86_64 			\
		--sys-type macho64 		\
		--asm-format macho64 	\
		--linker clang
else
	RUN_ARGS ?= 				\
		--arch x86_64 			\
		--sys-type linux64 		\
		--asm-format elf64 		\
		--linker gcc 			\
		--linker-no-pie 
endif

Z3_AVAILABLE := $(shell pkg-config --exists z3 2>/dev/null && echo 1 || echo 0)
ifeq ($(ENABLE_Z3),auto)
	Z3_ENABLED := $(Z3_AVAILABLE)
else
	Z3_ENABLED := $(ENABLE_Z3)
endif

ifeq ($(Z3_ENABLED),1)
	Z3_CFLAGS ?= $(shell pkg-config --cflags z3 2>/dev/null)
	Z3_LDLIBS ?= $(shell pkg-config --libs z3 2>/dev/null)
	ifeq ($(strip $(Z3_LDLIBS)),)
		Z3_LDLIBS = -lz3
	endif
else
	Z3_CFLAGS :=
	Z3_LDLIBS :=
endif

PLATFORM ?= $(shell uname -s | tr '[:upper:]' '[:lower:]')-$(shell uname -m | tr '[:upper:]' '[:lower:]')

SOURCES 			  := $(sort $(shell find src std -type f -name '*.c'))
BACKENDS 			  := X86_64_GNU_NASM X86_64_MACHO_NASM I386_GNU_NASM
DISABLED_BACKENDS     := $(foreach backend,$(BACKENDS),$(if $(filter 1,$(CPL_DISABLE_$(backend))),$(backend)))
DISABLED_BACKEND_DIRS := $(shell printf '%s\n' $(DISABLED_BACKENDS) | tr '[:upper:]' '[:lower:]')
SOURCES 			  := $(filter-out $(foreach backend,$(DISABLED_BACKEND_DIRS),src/asm/$(backend)/% src/lir/selector/$(backend)/%),$(SOURCES))

ifneq ($(filter I386_GNU_NASM,$(DISABLED_BACKENDS)),)
	SOURCES := $(filter-out src/lir/regalloc/gc/i386_gnu_precolor.c,$(SOURCES))
endif
ifeq ($(words $(filter X86_64_GNU_NASM X86_64_MACHO_NASM,$(DISABLED_BACKENDS))),2)
	SOURCES := $(filter-out src/lir/regalloc/gc/x86_64_gnu_precolor.c,$(SOURCES))
endif
ifeq ($(words $(DISABLED_BACKENDS)),3)
	SOURCES := $(filter-out src/lir/peephole/x86_64_gnu_nasm.c,$(SOURCES))
endif

OUTPUT 			= builds/$(PLATFORM)/aplc
OBJDIR 			= builds/$(PLATFORM)/obj
OBJECTS 		:= $(patsubst %.c,$(OBJDIR)/%.o,$(SOURCES))
DEPS 			:= $(OBJECTS:.o=.d)
BUILD_CONFIG    := $(OBJDIR)/.build-config
CCClib_SOURCES  := $(sort $(shell if [ -d "$(CCClib_SRC_DIR)" ]; then find "$(CCClib_SRC_DIR)" -maxdepth 1 -type f -name '*.apl'; fi))
CCClib_IMPLS 	:= $(sort $(shell if [ -d "$(CCClib_SRC_DIR)" ]; then find "$(CCClib_SRC_DIR)" -type f -name '*.apl' ! -name '*_h.apl'; fi))
CCClib_BUILDDIR := builds/$(PLATFORM)/CCClib
CCClib_OBJDIR   := $(CCClib_BUILDDIR)/obj
CCClib_OBJS     := $(patsubst $(CCClib_SRC_DIR)/%.apl,$(CCClib_OBJDIR)/%.o,$(CCClib_IMPLS))
CCClib_ARCHIVE  := $(CCClib_BUILDDIR)/libapl.a
COMPLETION_DIR  ?= completions

CPPFLAGS 		+= -Iinclude -DALLOC_BUFFER_SIZE=$(AVAILABLE_MEMORY) -DCPL_DEFAULT_INCLUDE_DIR=\"$(CCClibDIR)\" -DCPL_DEFAULT_RUNTIME_LIB=\"$(APLRUNTIMEDIR)/libcpl.a\"
CPPFLAGS        += $(addprefix -DCPL_DISABLE_,$(DISABLED_BACKENDS))
CFLAGS   		+= -std=gnu11 -Wall -Wno-int-conversion
LDFLAGS  		+=
LDLIBS   		+=

ifeq ($(BUILD),debug)
	CFLAGS += -g -O0
else ifeq ($(BUILD),release)
	CFLAGS += -O2
else
	$(error Unknown BUILD=$(BUILD), use debug or release)
endif

ifeq ($(PRINT_PARSE),1)
	CPPFLAGS += -DPRINT_PARSE
endif

ifeq ($(Z3_ENABLED),1)
	CPPFLAGS += -DAPL_ENABLE_Z3 $(Z3_CFLAGS)
	LDLIBS += $(Z3_LDLIBS)
endif

ifneq ($(filter error,$(LOGS)),)
	CPPFLAGS += -DERROR_LOGS
endif

ifneq ($(filter warn,$(LOGS)),)
	CPPFLAGS += -DWARNING_LOGS
endif

ifneq ($(filter info,$(LOGS)),)
	CPPFLAGS += -DINFO_LOGS
endif

ifneq ($(filter debug,$(LOGS)),)
	CPPFLAGS += -DDEBUG_LOGS
endif

ifneq ($(filter io,$(LOGS)),)
	CPPFLAGS += -DIO_OPERATION_LOGS
endif

ifneq ($(filter mem,$(LOGS)),)
	CPPFLAGS += -DMEM_OPERATION_LOGS
endif

ifneq ($(filter logging,$(LOGS)),)
	CPPFLAGS += -DLOGGING_LOGS
endif

ifneq ($(filter special,$(LOGS)),)
	CPPFLAGS += -DSPECIAL_LOGS
endif

all: $(OUTPUT) ## Build the compiler with the current configuration.

check-CCClib-src:
	@if [ ! -d "$(CCClib_SRC_DIR)" ] || [ -z "$$(find "$(CCClib_SRC_DIR)" -maxdepth 1 -type f -name '*.apl' -print -quit 2>/dev/null)" ]; then \
		echo "error: APL library source directory '$(CCClib_SRC_DIR)' is missing or empty."; \
		echo "       If it is a submodule, run: git submodule update --init --recursive $(CCClib_SRC_DIR)"; \
		exit 1; \
	fi

check-vscode-src:
	@if [ ! -f "$(VSCODE_DIR)/package.json" ] || [ ! -f "$(VSCODE_DIR)/Dockerfile" ]; then \
		echo "error: VS Code extension directory '$(VSCODE_DIR)' is missing or incomplete."; \
		echo "       If it is a submodule, run: git submodule update --init --recursive $(VSCODE_DIR)"; \
		exit 1; \
	fi

$(BUILD_CONFIG): FORCE
	@$(MKDIR_P) $(dir $@)
	@printf '%s\n' '$(CC)' '$(CPPFLAGS)' '$(CFLAGS)' '$(LDFLAGS)' '$(LDLIBS)' '$(SOURCES)' > $@.tmp
	@cmp -s $@.tmp $@ || cp $@.tmp $@
	@$(RM) $@.tmp

FORCE:

$(OUTPUT): $(OBJECTS) $(BUILD_CONFIG)
	@$(MKDIR_P) $(dir $@)
	$(CC) $(OBJECTS) -o $@ $(LDFLAGS) $(LDLIBS)

$(OBJDIR)/%.o: %.c Makefile $(BUILD_CONFIG)
	@$(MKDIR_P) $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c $< -o $@

$(CCClib_OBJDIR)/%.o: $(CCClib_SRC_DIR)/%.apl $(OUTPUT) | check-CCClib-src
	@$(MKDIR_P) $(dir $@)
	$(OUTPUT) $(RUN_ARGS) -c --output $@ $<

$(CCClib_ARCHIVE): $(CCClib_OBJS) | check-CCClib-src
	@$(MKDIR_P) $(dir $@)
	$(RM) $@
	$(AR) rcs $@ $^

CCClib: $(CCClib_ARCHIVE) ## Build the APL runtime static library.

docs-backend: ## Build the APL HTTP backend for the docs Playground.
	$(MAKE) PLATFORM=$(DOCS_BACKEND_PLATFORM) BUILD=$(BUILD) PRINT_PARSE=$(PRINT_PARSE) ENABLE_Z3=$(ENABLE_Z3) CCClib_SRC_DIR=$(CCClib_SRC_DIR) all CCClib
	$(DOCS_BACKEND_COMPILER) $(RUN_ARGS) docs/back/main.apl --output $(DOCS_BACKEND_OUTPUT)

docs-backend-run: docs-backend ## Build and run the APL docs backend on 127.0.0.1:8000.
	./$(DOCS_BACKEND_OUTPUT)

debug: ## Build a debug compiler.
	$(MAKE) BUILD=debug all

release: ## Build an optimized compiler.
	$(MAKE) BUILD=release PRINT_PARSE=0 all

install: $(OUTPUT) $(CCClib_ARCHIVE) | check-CCClib-src ## Install the compiler and APL standard library under PREFIX.
	$(INSTALL) -d $(DESTDIR)$(BINDIR) $(DESTDIR)$(CCClibDIR) $(DESTDIR)$(APLRUNTIMEDIR) $(DESTDIR)$(DOCDIR)
	$(INSTALL) -d $(DESTDIR)$(BASH_COMPLETION_DIR) $(DESTDIR)$(ZSH_COMPLETION_DIR) $(DESTDIR)$(FISH_COMPLETION_DIR)
	$(INSTALL) -m 0755 $(OUTPUT) $(DESTDIR)$(BINDIR)/aplc
	$(INSTALL) -m 0644 $(CCClib_SOURCES) $(DESTDIR)$(CCClibDIR)/
	$(INSTALL) -m 0644 $(CCClib_ARCHIVE) $(DESTDIR)$(APLRUNTIMEDIR)/libapl.a
	$(INSTALL) -m 0644 LICENSE $(DESTDIR)$(DOCDIR)/
	$(INSTALL) -m 0644 $(COMPLETION_DIR)/aplc.bash $(DESTDIR)$(BASH_COMPLETION_DIR)/aplc
	$(INSTALL) -m 0644 $(COMPLETION_DIR)/_aplc $(DESTDIR)$(ZSH_COMPLETION_DIR)/_aplc
	$(INSTALL) -m 0644 $(COMPLETION_DIR)/aplc.fish $(DESTDIR)$(FISH_COMPLETION_DIR)/aplc.fish

package: | check-CCClib-src ## Build a relocatable binary tarball with the standard library.
	$(MAKE) BUILD=release PRINT_PARSE=0 CCClib_SRC_DIR=$(CCClib_SRC_DIR) -B all CCClib
	$(RM) -r builds/package/apl-$(VERSION)
	$(INSTALL) -d builds/package/apl-$(VERSION)/bin builds/package/apl-$(VERSION)/lib/apl builds/package/apl-$(VERSION)/share/apl/include builds/package/apl-$(VERSION)/share/doc/apl
	$(INSTALL) -d builds/package/apl-$(VERSION)/share/bash-completion/completions builds/package/apl-$(VERSION)/share/zsh/site-functions builds/package/apl-$(VERSION)/share/fish/vendor_completions.d
	$(INSTALL) -m 0755 $(OUTPUT) builds/package/apl-$(VERSION)/bin/aplc
	$(INSTALL) -m 0644 $(CCClib_SOURCES) builds/package/apl-$(VERSION)/share/apl/include/
	$(INSTALL) -m 0644 $(CCClib_ARCHIVE) builds/package/apl-$(VERSION)/lib/apl/libapl.a
	$(INSTALL) -m 0644 LICENSE builds/package/apl-$(VERSION)/share/doc/apl/
	$(INSTALL) -m 0644 $(COMPLETION_DIR)/aplc.bash builds/package/apl-$(VERSION)/share/bash-completion/completions/aplc
	$(INSTALL) -m 0644 $(COMPLETION_DIR)/_aplc builds/package/apl-$(VERSION)/share/zsh/site-functions/_aplc
	$(INSTALL) -m 0644 $(COMPLETION_DIR)/aplc.fish builds/package/apl-$(VERSION)/share/fish/vendor_completions.d/aplc.fish
	tar -C builds/package -czf builds/apl-$(VERSION)-$(PLATFORM).tar.gz apl-$(VERSION)

run: $(OUTPUT) ## Compile INPUT with the built compiler.
	$(OUTPUT) $(RUN_ARGS) $(INPUT)

test: base-unit-test prod-unit-test std-test runtime-test cli-test backend-generator-test ## Run unit, standard library, runtime, CLI, and backend generator tests.

base-unit-test: ## Run module tests, e.g. make base-unit-test UTEST_BASE=code_utesting/ast.
	cd tests && $(PYTHON) test_compiler_in_general.py --path $(UTEST_BASE) --compiler "$(CC)" --output-dir $(TEST_OUTPUT_DIR)

prod-unit-test: ## Run module tests, e.g. make prod-unit-test UTEST_PROD=code_utesting/ast.
	cd tests && $(PYTHON) test_compiler_in_general.py --path $(UTEST_PROD) --compiler "$(CC)" --output-dir $(TEST_OUTPUT_DIR)

rewrite-test: ## Rewrite OUTPUT blocks for module tests.
	cd tests && $(PYTHON) test_compiler_in_general.py --path $(UTEST_BASE) --compiler "$(CC)" --output-dir $(TEST_OUTPUT_DIR) --base ../ --force-rewrite

std-test: ## Run std library tests, e.g. make std-test or make std-test STD_UTEST=std_utesting/list.
	@if [ "$(STD_UTEST)" = "std_utesting" ]; then \
		for dir in tests/std_utesting/*; do \
			if [ -d "$$dir" ]; then \
				name=$$(basename "$$dir"); \
				cd tests && $(PYTHON) test_standart_library.py --path "std_utesting/$$name" --compiler "$(CC)" --output-dir $(TEST_OUTPUT_DIR) --base ../ || exit 1; \
				cd ..; \
			fi; \
		done; \
	else \
		cd tests && $(PYTHON) test_standart_library.py --path $(STD_UTEST) --compiler "$(CC)" --output-dir $(TEST_OUTPUT_DIR) --base ../; \
	fi

csa-test: $(OUTPUT) ## Compare CSA diagnostics with expected test annotations.
	cd tests && $(PYTHON) csa_tests/run_csa_tests.py --compiler $(abspath $(OUTPUT)) --tests-dir csa_tests

runtime-test: $(OUTPUT) $(CCClib_ARCHIVE) ## Compile and run APL @[test] runtime tests with aplc --test.
	@$(MKDIR_P) "$(RUNTIME_TEST_OUTPUT)"
	@failed=0; \
	for src in $$(find "$(RUNTIME_TESTS)" -type f -name '*.apl' | sort); do \
		name=$$(echo "$$src" | sed 's#^$(RUNTIME_TESTS)/##; s#/#_#g; s#\.apl$$##'); \
		exe="$(RUNTIME_TEST_OUTPUT)/$$name"; \
		echo "compiling $$src"; \
		if ! $(OUTPUT) $(RUN_ARGS) --test -I "$(CCClib_SRC_DIR)" --output "$$exe" "$$src"; then \
			echo "error: failed to compile $$src" >&2; \
			failed=1; \
			continue; \
		fi; \
		echo "running $$src"; \
		"$$exe"; \
		status=$$?; \
		if [ $$status -ne 0 ]; then \
			echo "error: runtime test failed: $$src (exit $$status)" >&2; \
			failed=1; \
		fi; \
	done; \
	exit $$failed

cli-test: $(OUTPUT) ## Run builder CLI tests.
	cd tests && CC="$(CC)" CPLC_BINARY=$(abspath $(OUTPUT)) $(PYTHON) test_compiler_cli.py

build-test: ## Verify GCC selection and all backend combinations (requires nm).
	cd tests && CC="$(CC)" $(PYTHON) test_compiler_build.py

backend-generator-test: ## Verify backend scaffolding and generated C interfaces.
	cd tests && CC="$(CC)" $(PYTHON) test_back_generation.py

vscode-docker-build: | check-vscode-src ## Build the VS Code extension Docker image.
	docker build -t $(VSCODE_DOCKER_IMAGE) $(VSCODE_ABS_DIR)

vscode-docker-package: vscode-docker-build | check-vscode-src ## Build and package the VS Code extension in Docker.
	docker run --rm -v $(VSCODE_ABS_DIR):/app -v $(VSCODE_OUTPUT_DIR):/output $(VSCODE_DOCKER_IMAGE)

submodules: ## Initialize repository submodules.
	git submodule update --init --recursive

clean: ## Remove compiler build outputs.
	$(RM) -r builds

clean-tests: ## Remove test binaries.
	$(RM) -r tests/bin

distclean: clean clean-tests ## Remove all generated build/test outputs.

print-sources:
	@printf "%s\n" $(SOURCES)

print-config:
	@echo "CC=$(CC)"
	@echo "DISABLED_BACKENDS=$(strip $(DISABLED_BACKENDS))"
	@echo "BUILD=$(BUILD)"
	@echo "PLATFORM=$(PLATFORM)"
	@echo "OUTPUT=$(OUTPUT)"
	@echo "OBJDIR=$(OBJDIR)"
	@echo "PREFIX=$(PREFIX)"
	@echo "LIBDIR=$(LIBDIR)"
	@echo "CCClibDIR=$(CCClibDIR)"
	@echo "CCClib_SRC_DIR=$(CCClib_SRC_DIR)"
	@echo "APLRUNTIMEDIR=$(APLRUNTIMEDIR)"
	@echo "BASH_COMPLETION_DIR=$(BASH_COMPLETION_DIR)"
	@echo "ZSH_COMPLETION_DIR=$(ZSH_COMPLETION_DIR)"
	@echo "FISH_COMPLETION_DIR=$(FISH_COMPLETION_DIR)"
	@echo "CCClib_SOURCES=$(CCClib_SOURCES)"
	@echo "CCClib_IMPLS=$(CCClib_IMPLS)"
	@echo "CCClib_ARCHIVE=$(CCClib_ARCHIVE)"
	@echo "CPPFLAGS=$(CPPFLAGS)"
	@echo "CFLAGS=$(CFLAGS)"
	@echo "LDFLAGS=$(LDFLAGS)"
	@echo "LDLIBS=$(LDLIBS)"
	@echo "ENABLE_Z3=$(ENABLE_Z3)"
	@echo "Z3_AVAILABLE=$(Z3_AVAILABLE)"
	@echo "Z3_ENABLED=$(Z3_ENABLED)"
	@echo "Z3_CFLAGS=$(Z3_CFLAGS)"
	@echo "Z3_LDLIBS=$(Z3_LDLIBS)"
	@echo "LOGS=$(LOGS)"
	@echo "INPUT=$(INPUT)"
	@echo "RUN_ARGS=$(RUN_ARGS)"
	@echo "VSCODE_DIR=$(VSCODE_DIR)"
	@echo "VSCODE_DOCKER_IMAGE=$(VSCODE_DOCKER_IMAGE)"
	@echo "VSCODE_OUTPUT_DIR=$(VSCODE_OUTPUT_DIR)"

help:
	@awk 'BEGIN {FS = ":.*## "; printf "Usage: make <target> [VAR=value]\n\nTargets:\n"} /^[a-zA-Z0-9_.-]+:.*## / {printf "  %-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.DELETE_ON_ERROR:
.PHONY: FORCE build-test backend-generator-test
.PHONY: all check-CCClib-src check-vscode-src CCClib debug release install package run test prod-unit-test base-unit-test rewrite-test std-test csa-test runtime-test cli-test vscode-docker-build vscode-docker-package submodules clean clean-tests distclean print-sources print-config help

-include $(DEPS)
