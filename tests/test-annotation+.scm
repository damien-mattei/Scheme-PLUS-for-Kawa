;; test-annotation+.scm

;; Kawa Scheme version

;; the final pass of the type annotation in Kawa (SRFI-105/kawa-types.scm) : the declarations ::long ::double ::vector ,
;; ::int on request by (type int i) , the boxes of the values that leave the typed code.

(import (Scheme+) (tests rackunit))

ANNOTATION-ON

;; ℕ , ℤ , fixnum? : ::long (64 bits) , no overflow at 2^31
(define (twice-nat a)
  (type ℕ a)
  {a + a})
(check-equal? (twice-nat 2000000000) 4000000000)

;; (type int i) : ::int , asked by the program : the int of Java (32 bits) , that overflows silently when a value
;; too big is stored in the variable
(define (twice-int a)
  (type int a)
  {a + a})
(check-equal? (twice-int 21) 42)
(define (stored-in-int a)
  (type int i)
  {i <+ a}
  {i <- i + i}
  i)
(check-equal? (stored-in-int 2000000000) -294967296)
(check-equal? (stored-in-int 21) 42)

;; ℝ : ::double ; out of the typed code the flonums are numbers of Kawa : equal? and eqv? to the literals (a
;; java.lang.Double would not be)
(define (sq x)
  (type ℝ x)
  {x * x})
(check-equal? (sq 1.5) 2.25)
(check-equal? (list (sq 1.5) (sq 2.0)) '(2.25 4.0))
(check-true (eqv? (sq 2.0) 4.0))

;; a loop on a vector of flonums , its index ::int on request
(define (sum-vector v)
  (type #(ℝ) v)
  (type int i)
  (type ℝ s)
  {s <+ 0.0}
  (for ({i <+ 0} {i < (vector-length v)} {i <- i + 1})
       {s <- s + v[i]})
  s)
(check-equal? (sum-vector (vector 1.0 2.5 3.5)) 7.0)

;; an integer of the typed code given to a generic procedure : an exact integer of Kawa ((sqrt -4) is a complex , not
;; NaN as for a java.lang.Long)
(define (minus-four k)
  (type ℤ k)
  {k - 4})
(check-equal? (sqrt (minus-four 0)) (sqrt -4)) ; a complex , not NaN

;; the result of a typed procedure in a list , a vector , a hash table
(define (half x)
  (type ℝ x)
  {x / 2.0})
(check-equal? (vector (half 3.0)) #(1.5))
(check-equal? (member (half 3.0) '(1.0 1.5)) '(1.5))
