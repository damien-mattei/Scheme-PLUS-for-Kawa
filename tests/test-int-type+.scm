;; test-int-type+.scm

;; Kawa Scheme version

;; the type int of Java in a program that imports (Scheme+) : the procedure int of Scheme+ for Racket (the integer
;; part) is named integer-part in Kawa , so int is the type of Java (::int , (as int x)) , as without Scheme+.
;; Before (version 22.0) , (Scheme+) exported int : ::int was refused at compile time and (as int 3) failed at the
;; execution.

;; Author: Damien Mattei

(import (Scheme+) (tests rackunit))

;; a parameter , a definition , a let
(define (next (x ::int)) {x + 1})
(check-equal? (next 5) 6)

(define y ::int 7)
(check-equal? y 7)

(check-equal? (let ((i ::int 2)) {i * 3}) 6)

;; a loop on an int
(define (sum-below n)
  (let loop ((i ::int 0) (s 0))
    (if {i < n}
	(loop {i + 1} {s + i})
	s)))
(check-equal? (sum-below 10) 45)

;; the int of Java is 32 bits : it wraps (2000000000 + 2000000000)
(define (twice (a ::int)) ::int
  {a + a})
(check-equal? (twice 21) 42)
(check-equal? (twice 2000000000) -294967296)

;; a field of a class
(define-simple-class point ()
  (x ::int init: 3))
(define p (point))
(check-equal? p:x 3)

;; a conversion to int
(check-equal? (as int 3) 3)
(check-equal? (as int 3.9) 3)

;; the integer part : an exact integer of any size (the int of Scheme+ for Racket)
(check-equal? (integer-part 3.7) 3)
(check-equal? (integer-part -3.7) -3)
(check-equal? (integer-part 5) 5)
(check-equal? (integer-part 1e20) 100000000000000000000)
(check-true (exact? (integer-part 2.5)))
(check-equal? {(integer-part 7.9) + 1} 8)
