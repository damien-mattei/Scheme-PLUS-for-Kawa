# Makefile of the bootstrapping of the type annotation of Scheme+ for Kawa
# author: Damien Mattei

# The type annotation is written in Scheme+ (annot+.scm of this directory) : the converter of Kawa converts it into the
# library SRFI-105/annot+.scm , which the converter uses (bootstrapping).
#   make         : converts annot+.scm into parsed_files_directory/annot+.scm , with the converter and the libraries
#                  compiled in the directory of Scheme+ for Kawa (make in that directory first)
#   make diff    : compares it with the installed library SRFI-105/annot+.scm
#   make install : copies it into SRFI-105/annot+.scm ; then compile again (make in the directory of Scheme+ for Kawa) ;
#                  after make install a new make must give the same file
# SRFI-105/annot+.scm is generated : never edit it , edit annot+.scm of this directory.

SHELL := /bin/bash

SCHEME=kawa

# the directory of Scheme+ for Kawa , with its libraries compiled
SCHEME_PLUS_FOR_KAWA=../..

export CLASSPATH:=$(abspath $(SCHEME_PLUS_FOR_KAWA))

PARSER:=$(SCHEME) $(SCHEME_PLUS_FOR_KAWA)/curly-infix2prefix4kawa.scm

MODULE_DIRECTORY=parsed_files_directory

INSTALL_DIRECTORY=..

OBJECT=$(MODULE_DIRECTORY)/annot+.scm

all: $(MODULE_DIRECTORY) $(OBJECT)

$(MODULE_DIRECTORY) :
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

$(MODULE_DIRECTORY)/annot+.scm: annot+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

diff: $(OBJECT)
	diff $(INSTALL_DIRECTORY)/annot+.scm $(OBJECT) && echo "the converted file is the installed one"

install: $(OBJECT)
	@echo "Installing the converted file in $(INSTALL_DIRECTORY) :"
	cp $(OBJECT) $(INSTALL_DIRECTORY)/annot+.scm
	@echo "Done : compile it (make in the directory of Scheme+ for Kawa)."

clean:
	rm -rf $(MODULE_DIRECTORY)

.PHONY: all diff install clean
