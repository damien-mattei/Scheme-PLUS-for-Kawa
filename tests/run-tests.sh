#!/bin/bash
# run-tests.sh : the tests of Scheme+ for Kawa
# each tests/<name>+.scm (Scheme+) is converted by curly-infix2prefix4kawa.scm (sweet-infix2prefix4kawa.scm for the
# files <name>-sweet+.scm , written in sweet-expressions) , then run under SRFI 64 (run-test.scm) ; the failed checks
# are printed. Then the test suite of the sweet-expression reader (run-sweet-testsuite.scm) when all the tests are run. The libraries of Scheme+ must be compiled (kawa -C) in the directory
# $SCHEME_PLUS_FOR_KAWA (by default the directory of Scheme+ for Kawa , the parent of tests) ; the library
# (tests rackunit) is compiled here when needed.
# Usage : tests/run-tests.sh [--compiled] [name ...]   (default : all the tests)
#   --compiled : each converted test is compiled (kawa -C) , then its class is run
R=${SCHEME_PLUS_FOR_KAWA:-$(cd "$(dirname "$0")/.." && pwd)}
OUT=$(mktemp -d)
compiled=0
if [ "$1" = "--compiled" ]; then compiled=1 ; shift ; fi
names="$*"
names_given="$*"
[ -z "$names" ] && names=$(cd $R/tests && ls *+.scm | grep -v '^lib-' | sed 's/+\.scm$//')
export CLASSPATH=$R:$OUT${CLASSPATH:+:$CLASSPATH}
if [ ! -f $R/tests/rackunit.class ] || [ $R/tests/rackunit.scm -nt $R/tests/rackunit.class ]; then
  (cd $R && kawa -C tests/rackunit.scm > /dev/null 2>&1)
fi
status=0
# the libraries of the tests (tests/lib-*+.scm , written in Scheme+) : converted , then compiled in $OUT (in the classpath)
for lib in $(cd $R/tests && ls lib-*+.scm 2>/dev/null | sed 's/+\.scm$//'); do
  if ! (kawa $R/curly-infix2prefix4kawa.scm $R/tests/$lib+.scm > $OUT/$lib.scm 2> $OUT/$lib.err &&
	cd $OUT && kawa -d $OUT -C $lib.scm >> $OUT/$lib.err 2>&1 && ls $OUT/tests/$lib.class > /dev/null 2>&1); then
    echo "$lib : library not compiled" ; grep -v "warning\|note -\|^(compiling" $OUT/$lib.err | tail -5 ; status=1
  fi
done
for n in $names; do
  case $n in *-sweet) parser=sweet-infix2prefix4kawa.scm ;; *) parser=curly-infix2prefix4kawa.scm ;; esac
  if ! kawa $R/$parser $R/tests/$n+.scm > $OUT/$n.scm 2> $OUT/$n.err; then
    echo "$n : conversion failed" ; grep -v "warning" $OUT/$n.err | tail -5 ; status=1 ; continue
  fi
  if [ $compiled = 1 ]; then
    class=$(echo $n | tr '-' '_') # the name of the class of the file n.scm (Kawa : - is written _)
    mv $OUT/$n.scm $OUT/$class.scm
    if ! (cd $OUT && kawa -d $OUT -C $class.scm > $OUT/$n.err 2>&1); then
      echo "$n : compilation failed" ; grep -v "warning\|note -\|^(compiling" $OUT/$n.err | tail -5 ; status=1 ; continue
    fi
    run="$n --class $class"
  else
    run="$n $OUT/$n.scm"
  fi
  (cd $R/tests && kawa run-test.scm $run 2>&1 | grep -v "warning\|note -\|^%%%%\|^# of\|Writing full log") || status=1
done
rm -rf $OUT
if [ -z "$names_given" ]; then
  (cd $R/tests && kawa run-sweet-testsuite.scm 2>&1 | grep "tests ,") || status=1
fi
exit $status
