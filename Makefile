# Makefile of Scheme+ for Kawa
# author: Damien Mattei

# make           : compiles the libraries of Scheme+ (kawa -C) , in the order of their dependencies , then (Scheme+) and
#                  the libraries of the converter (SRFI-105/) ; the classes are written next to the sources. Scheme+ for
#                  Kawa must be compiled : its macros read data at expansion time , that Kawa does not give from the
#                  sources.
# make test      : the tests (tests/run-tests.sh) , each test converted then run
# make test-compiled : the same , each converted test compiled (kawa -C) then its class run
# make clean     : removes the classes
# A program is then converted and run with the directory of Scheme+ for Kawa in the classpath :
#   CLASSPATH=<this directory> kawa <this directory>/curly-infix2prefix4kawa.scm program+.scm > program.scm
#   CLASSPATH=<this directory> kawa program.scm

SHELL := /bin/bash

SCHEME=kawa

export CLASSPATH:=$(CURDIR)

# the libraries of Scheme+ , each one after the libraries it imports
ORDER=kawa-compat match exponential overload replace set-values-plus source-locations alternating-parameters atom \
	bitwise block condx conjunction declare defvar disjunction exponentiation factorial flonum-fixnum increment \
	insert int list little-greater-or-equal map-nested modulo multiply not-equal recursive-apply return slice \
	square-and-cubic-root syntax when-unless while-do def-function for-next-step if-parser infix lambda+ \
	operators-list array if-then-else operators program-type range superscript in-equalities infix-prefix \
	infix-prefix-postfix n-arity parser-declarations plus-minus-parser superscript-parser type pratt-infix-parser \
	infix-with-precedence-to-prefix care-of-quotes nfx parse-square-brackets bracket-apply def def+ def-nfx defun \
	lambda-x repeat-until assignment rec+

LIBRARIES=$(patsubst %,Scheme+/%.class,$(ORDER))

# the converter : its libraries import (Scheme+)
CONVERTER=SRFI-105/scheme-types.class SRFI-105/racket-types.class SRFI-105/annot+.class SRFI-105/kawa-types.class \
	SRFI-105/parser-common.class \
	SRFI-105/SRFI-105-curly-infix.class SRFI-105/kawa-writer.class SRFI-110/kernel.class

all: $(LIBRARIES) Scheme+.class $(CONVERTER)

# each library depends on its source and on the library compiled before it : a change recompiles the libraries after it
previous:=
$(foreach lib,$(ORDER),$(eval Scheme+/$(lib).class: Scheme+/$(lib).scm $(previous))$(eval previous:=Scheme+/$(lib).class))

Scheme+/match.class: Scheme+/match.upstream.scm

Scheme+.class: Scheme+.scm $(LIBRARIES)

# the type annotation : SRFI-105/annot+.scm is generated from SRFI-105/bootstrapping/annot+.scm (make in that directory)
SRFI-105/scheme-types.class: SRFI-105/scheme-types.scm Scheme+.class
SRFI-105/racket-types.class: SRFI-105/racket-types.scm SRFI-105/scheme-types.class
SRFI-105/annot+.class: SRFI-105/annot+.scm SRFI-105/racket-types.class
SRFI-105/kawa-types.class: SRFI-105/kawa-types.scm SRFI-105/annot+.class
SRFI-105/parser-common.class: SRFI-105/parser-common.scm SRFI-105/kawa-types.class
SRFI-105/SRFI-105-curly-infix.class: SRFI-105/SRFI-105-curly-infix.scm SRFI-105/parser-common.class
SRFI-105/kawa-writer.class: SRFI-105/kawa-writer.scm SRFI-105/SRFI-105-curly-infix.class
# the reader of SRFI 110 (sweet-expressions) , for sweet-infix2prefix4kawa.scm
SRFI-110/kernel.class: SRFI-110/kernel.scm SRFI-105/kawa-writer.class

%.class: %.scm
	@echo COMPILING $< :
	$(SCHEME) -C $< 2>&1 | grep -v "warning" ; test -f $@

test: all
	tests/run-tests.sh

test-compiled: all
	tests/run-tests.sh --compiled

clean:
	rm -f Scheme+/*.class Scheme+.class SRFI-105/*.class SRFI-110/*.class tests/*.class

.PHONY: all test test-compiled clean
