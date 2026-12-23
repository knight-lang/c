CC?=gcc
CFLAGS+=-Wall -Wextra -Wpedantic -std=c11
SRCDIR?=src
OBJDIR?=obj
CORPUSDIR?=corpus

exe=knight
dyn=libknight.so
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
	-@rm -fr $(OBJDIR) $(exe) $(dyn) $(CORPUSDIR)

optimized: $(objects)
	$(CC) $(CFLAGS) -o $(exe) $(source_files)

$(exe): $(objects)
	$(CC) $(CFLAGS) -o $@ $+ -lm

$(dyn): $(objects)
	$(CC) $(CFLAGS) -shared -o $@ $+

$(CORPUSDIR):
	@mkdir -p $(CORPUSDIR)

$(OBJDIR):
	@mkdir -p $(OBJDIR)

$(objects): | $(OBJDIR)

$(OBJDIR)/%.o: $(SRCDIR)/%.c
	$(CC) $(CFLAGS) -c $< -o $@
