#!/bin/bash

# convert curly infix scheme to prefix scheme

# example: ./scheme+2kawa.sh test-kawa+.scm   -> test-kawa.scm
#          ./scheme+2kawa.sh --kawa test-kawa+.scm   (the options of curly-infix2prefix4kawa.scm , before the file)
# the libraries of Scheme+ for Kawa must be compiled first (kawa -C) ; to run the converted program from another
# directory : CLASSPATH=$SCHEME_PLUS_FOR_KAWA kawa test-kawa.scm


if [ $# -eq 0 ]
  then
      echo "No arguments supplied"
      exit 1
fi


if [ -z ${SCHEME_PLUS_FOR_KAWA+x} ];
  then
    echo "SCHEME_PLUS_FOR_KAWA is unset,set it to the path to Scheme+ for Kawa";
    exit 1
  # else
  #   echo "SCHEME_PLUS_FOR_KAWA is set to '$SCHEME_PLUS_FOR_KAWA'";
fi

filename_with_ext=${@: -1} # the last argument , the options before it
options=("${@:1:$#-1}")

extension="${filename_with_ext##*.}"

filename="${filename_with_ext%.*}"
output_filename="${filename%+*}"

# echo $filename
# echo $output_filename
# echo $extension

if [ "$filename" = "$output_filename" ]; then
    echo "Error: input and output files are equal"
    exit 1
fi


# the compiled libraries of Scheme+ in the classpath : else Kawa compiles them again from their sources at each run
CLASSPATH=$SCHEME_PLUS_FOR_KAWA${CLASSPATH:+:$CLASSPATH} kawa $SCHEME_PLUS_FOR_KAWA/curly-infix2prefix4kawa.scm "${options[@]}" $filename_with_ext > $output_filename.$extension





