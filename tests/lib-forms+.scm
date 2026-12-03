;; lib-forms+.scm

;; Kawa Scheme version

;; a library written in Scheme+ , compiled (kawa -C) by tests/run-tests.sh before the tests : the forms of Scheme+ used
;; in a compiled library (Kawa resolves a library at compile time , not as a program). Checked by test-library+.scm.

(define-library (tests lib-forms)

  ;; the names of (Scheme+) that are also in (kawa base) are excluded from (kawa base)
  (import (except (kawa base) ! define do if when unless)
	  (Scheme+))

  (export lf-if lf-if-1 lf-if-then-else lf-if-then lf-if-else lf-when lf-unless lf-condx lf-for lf-def lf-bracket
	  lf-slice lf-while lf-repeat lf-do lf-flight)

  (begin

    (define (lf-if k) (if (> k 0) 'pos 'neg))
    (define (lf-if-1 k) (if (> k 0) 'pos))
    (define (lf-if-then-else k) (if (> k 0) then (define d (* 2 k)) d else 'neg))
    (define (lf-if-then k) (if (> k 0) then 'pos))
    (define (lf-if-else k) (if (> k 0) else 'not-pos))
    (define (lf-when k) (when (> k 0) 'pos))
    (define (lf-unless k) (unless (> k 0) 'neg))
    (define (lf-condx k) (condx ((= k 0) 'zero) (exec (define j (* 2 k))) ((= j 4) 'two) (else 'other)))
    (define (lf-for n) {s <+ 0} (for ({i <+ 0} {i < n} {i <- i + 1}) {s <- s + i}) s)
    (def (lf-def k) (when (> k 0) (return 'pos)) 'neg)
    (define (lf-bracket v) {v[0] <- 9} {v[0]})
    (define (lf-slice v) {v[1 : 3]})
    (define (lf-while n) {s <+ 0} (while {n > 0} {s <- s + n} {n <- n - 1}) s)
    (define (lf-repeat n) {s <+ 0} (repeat {s <- s + 1} until {s >= n}) s)
    (define (lf-do n) (do ((i 0 (+ i 1)) (s 0 (+ s i))) ((= i n) s)))
    ;; the Syracuse flight : an if in the step of a do
    (define (lf-flight k) (do ((k k (if (= (remainder k 2) 0) (quotient k 2) (+ (* 3 k) 1))) (len 0 (+ len 1))) ((= k 1) len)))

    )) ; end library
