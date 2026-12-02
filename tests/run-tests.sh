#!/bin/bash
# run-tests.sh : the tests of Scheme+ for Kawa
# each tests/<name>+.scm (Scheme+) is converted by curly-infix2prefix4kawa.scm , then run under SRFI 64 (run-test.scm) ;
# the failed checks are printed. The libraries of Scheme+ must be compiled (kawa -C) in the directory
# $SCHEME_PLUS_FOR_KAWA (by default the directory of Scheme+ for Kawa , the parent of tests) ; the library
# (tests rackunit) is compiled here when needed.
# Usage : tests/run-tests.sh [--compiled] [name ...]   (default : all the tests)
#   --compiled : each converted test is compiled (kawa -C) , then its class is run
R=${SCHEME_PLUS_FOR_KAWA:-$(cd "$(dirname "$0")/.." && pwd)}
OUT=$(mktemp -d)
compiled=0
if [ "$1" = "--compiled" ]; then compiled=1 ; shift ; fi
names="$*"
[ -z "$names" ] && names=$(cd $R/tests && ls *+.scm | sed 's/+\.scm$//')
export CLASSPATH=$R:$OUT${CLASSPATH:+:$CLASSPATH}
if [ ! -f $R/tests/rackunit.class ] || [ $R/tests/rackunit.scm -nt $R/tests/rackunit.class ]; then
  (cd $R && kawa -C tests/rackunit.scm > /dev/null 2>&1)
fi
status=0
for n in $names; do
  if ! kawa $R/curly-infix2prefix4kawa.scm $R/tests/$n+.scm > $OUT/$n.scm 2> $OUT/$n.err; then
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
exit $status
