# common.mk : the rules shared by the Makefiles of the examples of Scheme+ for Kawa (examples/Makefile and the
# Makefiles of its sub directories)
# author: Damien Mattei

# A Makefile that includes it gives before the include :
#   SCHEME_PLUS_FOR_KAWA : the directory of Scheme+ for Kawa , with its libraries compiled (kawa -C)
#   PROGRAMS : the programs of its directory (their names without .scm) , compiled with --main
# and after the include , for each library of its directory :
#   $(eval $(call library-rule,<source>,<class>))  ; ex. : $(eval $(call library-rule,matrix+.scm,matrix+))
# (the class of a library has the name of the library : (matrix-by-vectors) in matrix-by-vectors.class) and adds the
# class to LIBRARY_CLASSES.
#
# The classes are in two directories : the classes of the libraries in libraries_classes_directory/ , the classes of
# the programs in classes_files_directory/ . A program run as a script or loaded in the REPL is given only the classes
# of the libraries : the classes of the same program , already compiled , would be loaded in place of the source (with
# a class of Kawa (define-simple-class) it would fail).

SHELL := /bin/bash

SCHEME=kawa

# the converters of Scheme+ for Kawa : the files *-sweet+.scm are written in sweet-expressions (SRFI 110)
PARSER=$(SCHEME_PLUS_FOR_KAWA)/curly-infix2prefix4kawa.scm
SWEET_PARSER=$(SCHEME_PLUS_FOR_KAWA)/sweet-infix2prefix4kawa.scm

# --kawa : the square brackets alone ([1 2 3]) have the meaning of Kawa in the whole file , else they are parentheses
PARSER_OPTIONS=

# sub directory where the converted files are written
MODULE_DIRECTORY=output_files_directory

# sub directory where the classes of the libraries are written
LIBRARIES_DIRECTORY=libraries_classes_directory

# sub directory where the classes of the programs are written
CLASSES_DIRECTORY=classes_files_directory

# the libraries of Scheme+ and the libraries of this directory : to convert , to compile , to run a script or in the REPL
LIBRARIES_CLASSPATH:=$(abspath $(SCHEME_PLUS_FOR_KAWA)):$(abspath $(LIBRARIES_DIRECTORY))
# and the classes of the programs : to run a compiled program
RUN_CLASSPATH:=$(LIBRARIES_CLASSPATH):$(abspath $(CLASSES_DIRECTORY))

export CLASSPATH:=$(LIBRARIES_CLASSPATH)

SOURCES=$(wildcard *+.scm)

OBJECT=$(addprefix $(MODULE_DIRECTORY)/,$(SOURCES))

PROGRAM_CLASSES=$(addprefix $(CLASSES_DIRECTORY)/,$(addsuffix .class,$(PROGRAMS)))

all: $(OBJECT) $(PROGRAM_CLASSES)

$(MODULE_DIRECTORY) $(LIBRARIES_DIRECTORY) $(CLASSES_DIRECTORY):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

$(MODULE_DIRECTORY)/%-sweet+.scm: %-sweet+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(SCHEME) $(SWEET_PARSER) $(PARSER_OPTIONS) $< > $@

$(MODULE_DIRECTORY)/%+.scm: %+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(SCHEME) $(PARSER) $(PARSER_OPTIONS) $< > $@

# a library is compiled without --main , in libraries_classes_directory/
define library-rule
$(LIBRARIES_DIRECTORY)/$(2).class: $(MODULE_DIRECTORY)/$(1) | $(LIBRARIES_DIRECTORY)
	@echo COMPILING $$< :
	cd $(MODULE_DIRECTORY) && $(SCHEME) -d ../$(LIBRARIES_DIRECTORY) -C $(1)
endef

# a program is compiled with --main (it can be run by its class) , in classes_files_directory/ , after the libraries
# (LIBRARY_CLASSES , given after the include : expanded when the rule is used)
.SECONDEXPANSION:
$(CLASSES_DIRECTORY)/%+.class: $(MODULE_DIRECTORY)/%+.scm $$(LIBRARY_CLASSES) | $(CLASSES_DIRECTORY)
	@echo COMPILING $< :
	cd $(MODULE_DIRECTORY) && $(SCHEME) --main -d ../$(CLASSES_DIRECTORY) -C $*+.scm

clean:
	rm -rf $(MODULE_DIRECTORY) $(LIBRARIES_DIRECTORY) $(CLASSES_DIRECTORY)

.PHONY: all clean
