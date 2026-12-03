# Makefile of the examples of Scheme+ for Kawa
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ , then compiles them in
#        classes_files_directory/ (the libraries (matrix+) and (matrix-by-vectors) , and the programs)
# make retro , make retro-v3 , make sssdyna , make sweet : runs a program (with the type annotation of their sources , estimated :
#        retro 1 min 14 s , retro-v3 1 min 12 s , measured)
# The back propagation in two versions : retro (v2 , translated from Scheme+ for Guile , library (matrix+) , a record)
# and retro-v3 (translated from Scheme+ for Racket , library (matrix-by-vectors) , a class of Kawa , random with a seed)
# The libraries of Scheme+ for Kawa must be compiled first (kawa -C) in the directory SCHEME_PLUS_FOR_KAWA :
#   make SCHEME_PLUS_FOR_KAWA=/path/to/compiled/Scheme+

SHELL := /bin/bash

SCHEME=kawa

# the directory of Scheme+ for Kawa , with its libraries compiled
SCHEME_PLUS_FOR_KAWA=..

# the converters of Scheme+ for Kawa : the files *-sweet+.scm are written in sweet-expressions (SRFI 110)
PARSER:=$(SCHEME_PLUS_FOR_KAWA)/curly-infix2prefix4kawa.scm
SWEET_PARSER:=$(SCHEME_PLUS_FOR_KAWA)/sweet-infix2prefix4kawa.scm

# --kawa : the square brackets alone ([1 2 3]) have the meaning of Kawa in the whole file , else they are parentheses
PARSER_OPTIONS=

# sub directory where the converted files are written
MODULE_DIRECTORY=output_files_directory

# sub directory where the Java classes are written
CLASSES_DIRECTORY=classes_files_directory

# the libraries of Scheme+ and the classes of this directory
export CLASSPATH:=$(abspath $(SCHEME_PLUS_FOR_KAWA)):$(abspath $(CLASSES_DIRECTORY))

SOURCES=$(wildcard *+.scm)

OBJECT=$(addprefix $(MODULE_DIRECTORY)/,$(SOURCES))

# the libraries first : the programs import them. The class of a library has the name of the library : (matrix+) in
# matrix+.class , (matrix-by-vectors) in matrix-by-vectors.class
LIBRARIES=$(CLASSES_DIRECTORY)/matrix+.class $(CLASSES_DIRECTORY)/matrix-by-vectors.class

CLASSES=$(LIBRARIES) \
	$(CLASSES_DIRECTORY)/exo_retropropagationNhidden_layers_matrix_v2_by_vectors4kawa+.class \
	$(CLASSES_DIRECTORY)/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa+.class \
	$(CLASSES_DIRECTORY)/SssDyna+.class \
	$(CLASSES_DIRECTORY)/example-sweet+.class

all: $(OBJECT) $(CLASSES)

$(MODULE_DIRECTORY) $(CLASSES_DIRECTORY):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

$(MODULE_DIRECTORY)/%-sweet+.scm: %-sweet+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(SCHEME) $(SWEET_PARSER) $(PARSER_OPTIONS) $< > $@

$(MODULE_DIRECTORY)/%+.scm: %+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(SCHEME) $(PARSER) $(PARSER_OPTIONS) $< > $@

# a program is compiled with --main (it can be run by its class) , a library without
$(CLASSES_DIRECTORY)/matrix+.class: $(MODULE_DIRECTORY)/matrix+.scm | $(CLASSES_DIRECTORY)
	@echo COMPILING $< :
	cd $(MODULE_DIRECTORY) && $(SCHEME) -d ../$(CLASSES_DIRECTORY) -C matrix+.scm

$(CLASSES_DIRECTORY)/matrix-by-vectors.class: $(MODULE_DIRECTORY)/matrix-by-vectors+.scm | $(CLASSES_DIRECTORY)
	@echo COMPILING $< :
	cd $(MODULE_DIRECTORY) && $(SCHEME) -d ../$(CLASSES_DIRECTORY) -C matrix-by-vectors+.scm

$(CLASSES_DIRECTORY)/%+.class: $(MODULE_DIRECTORY)/%+.scm $(LIBRARIES) | $(CLASSES_DIRECTORY)
	@echo COMPILING $< :
	cd $(MODULE_DIRECTORY) && $(SCHEME) --main -d ../$(CLASSES_DIRECTORY) -C $*+.scm

retro: all
	$(SCHEME) exo_retropropagationNhidden_layers_matrix_v2_by_vectors4kawa+

retro-v3: all
	$(SCHEME) exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa+

sweet: all
	$(SCHEME) example-sweet+

sssdyna: all
	$(SCHEME) SssDyna+

clean:
	rm -rf $(MODULE_DIRECTORY) $(CLASSES_DIRECTORY)

.PHONY: all retro retro-v3 sweet sssdyna clean
