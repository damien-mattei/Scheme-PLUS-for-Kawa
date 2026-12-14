;; test-kawa-member+.scm

;; Kawa Scheme version

;; the access to a member after an expression , as the reader of Kawa : (point):x is ($lookup$ (point) (quasiquote x)) ,
;; in every mode. Before (version 22.0) the reader of Scheme+ read (point):x as two data , (point) and the symbol :x.

;; Author: Damien Mattei

(import (Scheme+) (tests rackunit))

(define-simple-class point ()
  (x ::int init: 3)
  (y ::int init: 4)
  ((sum) {x + y}))

;; a field , a method
(check-equal? (point):x 3)
(check-equal? ((point):sum) 7)

;; in an infix expression
(check-equal? {(point):x + (point):y} 7)
{z <+ (point):y * 10}
(check-equal? z 40)

;; repeated : (f a):b:c
(define (make-list-of-strings) (java.util.ArrayList))
(define l (make-list-of-strings))
(l:add "abc")
(check-equal? ((l:get 0):length) 3)
(check-equal? ((make-list-of-strings):size) 0)
(define s ::String "abc")
(check-equal? ((s:toUpperCase):length) 3)
(check-equal? '(f a):b:c '($lookup$ ($lookup$ (f a) (quasiquote b)) (quasiquote c)))

;; after a string , a vector
(check-equal? ("abcd":length) 4)
(check-equal? ("abcd":charAt 1) #\b)

;; without a name after the colon , the data are read as before
(check-equal? (length (list (point) ': 'b)) 3)
