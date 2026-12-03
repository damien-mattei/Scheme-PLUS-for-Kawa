# Makefile of the back propagation , version 3 (translated from Scheme+ for Racket) , of Scheme+ for Kawa
# author: Damien Mattei

# make              : converts this program and the library (matrix-by-vectors) (matrix-by-vectors+.scm) in
#                     output_files_directory/ , compiles the library in libraries_classes_directory/ and the program
#                     in classes_files_directory/
# make retro        : runs the compiled program (about 1 min 12 s)
# make retro-script : runs the converted program as a script (Kawa compiles it in memory)
# make retro-repl   : starts the REPL of Kawa in this terminal , where the program is loaded by the command displayed
# make clean
# The libraries of Scheme+ for Kawa must be compiled first (kawa -C) in the directory SCHEME_PLUS_FOR_KAWA :
#   make SCHEME_PLUS_FOR_KAWA=/path/to/compiled/Scheme+

# the directory of Scheme+ for Kawa , with its libraries compiled
SCHEME_PLUS_FOR_KAWA=../..

PROGRAM=exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa+

PROGRAMS=$(PROGRAM)

include ../common.mk

# the library (matrix-by-vectors) , in matrix-by-vectors.class
$(eval $(call library-rule,matrix-by-vectors+.scm,matrix-by-vectors))
LIBRARY_CLASSES=$(LIBRARIES_DIRECTORY)/matrix-by-vectors.class

retro: all
	CLASSPATH=$(RUN_CLASSPATH) $(SCHEME) $(PROGRAM)

retro-script: all
	$(SCHEME) $(MODULE_DIRECTORY)/$(PROGRAM).scm

# --console : the REPL in this terminal (without it , Kawa opens a new window when its input is not a terminal)
retro-repl: all
	@echo 'type : (load "$(MODULE_DIRECTORY)/$(PROGRAM).scm")'
	$(SCHEME) --console

.PHONY: retro retro-script retro-repl
