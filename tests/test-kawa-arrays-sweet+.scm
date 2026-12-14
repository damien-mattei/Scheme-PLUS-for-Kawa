;; test-kawa-arrays-sweet+.scm

;; Kawa Scheme version

;; the Java array types in sweet-expressions , in the mode of Kawa (KAWA-MODE-ON at the top level) : an empty x[] is
;; the Java array type , as the reader of Kawa ($bracket-apply$ x) ; v[i] stays the access of Scheme+ ; a type after
;; :: is written with a space (:: int[]) , the reader of Kawa splitting ::int.

;; Author: Damien Mattei

import (Scheme+) (tests rackunit)

KAWA-MODE-ON

define a :: int[] int[](1 2 3)
check-equal? a(1) 2
check-equal? a:length 3
check-true instance?(a int[])

define sum-array(v :: int[])
  let loop ((i 0) (s 0))
    if {i < v:length}
      loop {i + 1} {s + v(i)}
      s

check-equal? sum-array(a) 6

define m :: int[][] int[][](int[](1 2) int[](3 4))
check-equal? m(1)(0) 3

define s :: String[] String[]("x" "y")
check-equal? s(1) "y"

check-equal? {a(0) + a(2)} 4

; the access and the assignment of Scheme+ on a Java array
check-equal? {a[0] + m[1 0]} 4
{a[1] <- 9}
check-equal? a[1] 9
{a[1 :] <- int[](5 6)}
check-equal? a[2] 6

; the access to a member after an expression : (f):x , g(a):b
define-simple-class point ()
  x ::int init: 3
check-equal? (point):x 3
check-equal? point():x 3
check-equal? {(point):x + 1} 4
