CC?=gcc
CFLAGS+=-Wall -Wextra -Wpedantic -std=c11
SRCDIR?=src
OBJDIR?=obj
BINDIR?=bin
CORPUSDIR?=corpus

exe=$(BINDIR)/knight
dyn=$(BINDIR)/libknight.so
source_files=$(wildcard $(SRCDIR)/*.c)
objects=$(patsubst $(SRCDIR)/%.c,$(OBJDIR)/%.o,$(source_files))

KN_FLAGS?=-DKN_AST_CACHE -DKN_STRING_CACHE # -DKN_USE_REFCOUNT
KN_DEFINES?= # nothing; used for `KN_DEFINES='-DKN_EXT_...' make`

override CFLAGS+=-F$(SRCDIR)

ifeq ($(MAKECMDGOALS),fuzzer) 
override CFLAGS+=-g -fsanitize=address,undefined,fuzzer -DKN_FUZZING
else ifeq ($(MAKECMDGOALS),debug)
override CFLAGS+=-g -fsanitize=address,undefined
else
override CFLAGS+=-O2 -flto -DNDEBUG
	ifeq ($(MAKECMDGOALS),optimized)
	override CFLAGS+=-O3 -DKN_RECKLESS
	endif
endif

ifdef COMPUTED_GOTOS
override CFLAGS+=-DKN_COMPUTED_GOTOS -Wno-gnu-label-as-value -Wno-gnu-designator
endif

override CFLAGS+=$(KN_FLAGS) $(KN_DEFINES)

.PHONY: all optimized clean shared fuzzer

all: $(exe)
debug: $(exe)
shared: $(dyn)

fuzzer: $(exe) $(CORPUSDIR)
	@echo "0" > $(CORPUSDIR)/initial.txt

clean:
	-@rm -fr $(OBJDIR) $(BINDIR) $(CORPUSDIR)

optimized: $(objects) | $(BINDIR)
	$(CC) $(CFLAGS) -o $(exe) $(source_files)

$(exe): $(objects) | $(BINDIR)
	$(CC) $(CFLAGS) -o $@ $+ -lm

$(dyn): $(objects) | $(BINDIR)
	$(CC) $(CFLAGS) -shared -o $@ $+

$(BINDIR):
	@mkdir -p $(BINDIR)

$(CORPUSDIR):
	@mkdir -p $(CORPUSDIR)

$(OBJDIR):
	@mkdir -p $(OBJDIR)

$(objects): | $(OBJDIR)

$(OBJDIR)/%.o: $(SRCDIR)/%.c
	$(CC) $(CFLAGS) -c $< -o $@
