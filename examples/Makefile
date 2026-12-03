# Makefile of the examples of Scheme+ for Kawa
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ , then compiles them in
#        classes_files_directory/ ; then the same in the directories of the back propagation (retropropagation-v2/ ,
#        retropropagation-v3/)
# make sssdyna , make sweet : runs a program
# The back propagation in two versions , each one in its directory with its library of matrices and its Makefile :
#   retropropagation-v2/ : translated from Scheme+ for Guile , library (matrix+) , a record ;
#   retropropagation-v3/ : translated from Scheme+ for Racket , library (matrix-by-vectors) , a class of Kawa , random
#                          with a seed ;
#   in the directory of the version : make retro (the compiled program , about 1 min 15 s) , make retro-script (the
#   program as a script) , make retro-repl (the REPL of Kawa)
# make clean : here and in both directories
# The libraries of Scheme+ for Kawa must be compiled first (kawa -C) in the directory SCHEME_PLUS_FOR_KAWA :
#   make SCHEME_PLUS_FOR_KAWA=/path/to/compiled/Scheme+

# the directory of Scheme+ for Kawa , with its libraries compiled
SCHEME_PLUS_FOR_KAWA=..

PROGRAMS=SssDyna+ example-sweet+

# the directories of the back propagation
SUBDIRECTORIES=retropropagation-v2 retropropagation-v3

include common.mk

# no library in this directory
LIBRARY_CLASSES=

# the directory of Scheme+ for Kawa , for the sub directories (relative to them)
SUB_SCHEME_PLUS_FOR_KAWA=$(if $(filter /%,$(SCHEME_PLUS_FOR_KAWA)),$(SCHEME_PLUS_FOR_KAWA),../$(SCHEME_PLUS_FOR_KAWA))

all: subdirectories

subdirectories:
	for d in $(SUBDIRECTORIES); do $(MAKE) -C $$d SCHEME_PLUS_FOR_KAWA=$(SUB_SCHEME_PLUS_FOR_KAWA) all || exit 1; done

sweet: $(CLASSES_DIRECTORY)/example-sweet+.class
	CLASSPATH=$(RUN_CLASSPATH) $(SCHEME) example-sweet+

sssdyna: $(CLASSES_DIRECTORY)/SssDyna+.class
	CLASSPATH=$(RUN_CLASSPATH) $(SCHEME) SssDyna+

clean: clean-subdirectories

clean-subdirectories:
	for d in $(SUBDIRECTORIES); do $(MAKE) -C $$d clean; done

.PHONY: subdirectories sweet sssdyna clean-subdirectories
