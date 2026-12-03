;; test-library+.scm

;; Kawa Scheme version

;; the forms of Scheme+ used in a compiled library : (tests lib-forms) , made from tests/lib-forms+.scm and compiled by
;; tests/run-tests.sh (in a program they are checked by the other tests)

(import (Scheme+) (tests rackunit) (tests lib-forms))

(check-equal? (lf-if 1) 'pos)
(check-equal? (lf-if -1) 'neg)
(check-equal? (lf-if-1 1) 'pos)
(check-equal? (lf-if-then-else 3) 6)
(check-equal? (lf-if-then-else -3) 'neg)
(check-equal? (lf-if-then 1) 'pos)
(check-equal? (lf-if-else -1) 'not-pos)
(check-equal? (lf-when 1) 'pos)
(check-equal? (lf-unless -1) 'neg)
(check-equal? (lf-condx 0) 'zero)
(check-equal? (lf-condx 2) 'two)
(check-equal? (lf-condx 5) 'other)
(check-equal? (lf-for 5) 10)
(check-equal? (lf-def 1) 'pos)
(check-equal? (lf-def -1) 'neg)
(check-equal? (lf-bracket (vector 1 2 3)) 9)
(check-equal? (lf-slice (vector 1 2 3 4)) #(2 3))
(check-equal? (lf-while 4) 10)
(check-equal? (lf-repeat 3) 3)
(check-equal? (lf-do 5) 10)
(check-equal? (lf-flight 27) 111)
