;; test-kawa-arrays+.scm

;; Kawa Scheme version

;; the Java array types and the generic types of Kawa in the mode of Kawa (KAWA-MODE-ON) : a [ ... ] written right
;; after a datum is read as the reader of Kawa does , ($bracket-apply$ datum ...) : int[] , String[] , int[][] ,
;; java.util.List[String] , ::int[] ; inside { } only an empty x[] is a type , v[i] stays the access of Scheme+.
;; Before (version 22.0) , the reader of Scheme+ cut int[] in two : (int[] 1 2 3) was read (int ($bracket-list$) 1 2 3).

;; Author: Damien Mattei

(import (Scheme+) (tests rackunit))

KAWA-MODE-ON

;; an array of int , made then typed
(define a ::int[] (int[] 1 2 3))
(check-equal? (a 1) 2)
(check-equal? a:length 3)
(check-true (instance? a int[]))

;; a parameter and a result of type array
(define (sum-array v::int[]) ::int
  (let loop ((i ::int 0) (s ::int 0))
    (if {i < v:length}
	(loop {i + 1} {s + (v i)})
	s)))
(check-equal? (sum-array a) 6)

(define (make-doubles n) ::double[]
  (double[] length: n))
(define d (make-doubles 4))
(check-equal? d:length 4)

;; the access and the assignment of Kawa on a Java array , in infix expressions
(check-equal? {(a 0) + (a 2)} 4)
(set! (a 1) 20)
(check-equal? (a 1) 20)

;; the access and the assignment of Scheme+ on a Java array (no negative index : Java refuses them)
(check-equal? {a[0] + a[2]} 4)
{a[1] <- 30}
(check-equal? {a[1]} 30)
(define i 2)
{a[i] <- {a[i] * 10}}
(check-equal? (a 2) 30)
(check-equal? (vector-ref (vector {a[0]}) 0) 1)
(check-exn exn? (lambda () {a[-1]})) ; the error of Java : ArrayIndexOutOfBoundsException

;; the slices of Scheme+ on a Java array : a copy , positive indexes , no step
(define b ::int[] (int[] 10 20 30 40 50))
(define c {b[1 : 3]})
(check-equal? (list (c 0) (c 1)) '(20 30))
(define d1 {b[3 :]})
(check-equal? (list d1:length (d1 0)) '(2 40))
(define d2 {b[: 2]})
(check-equal? (list d2:length (d2 1)) '(2 20))
(define d3 {b[:]})
(set! (d3 0) 99)
(check-equal? (list (d3 0) (b 0)) '(99 10))

;; the assignment of the slices : the elements of an other array , a vector or a string are copied
(define e ::int[] (int[] 0 0 0 0 0))
{e[1 : 3] <- (int[] 7 8 9)} ; the first 2 elements
(check-equal? (vector->list e) '(0 7 8 0 0))
{e[3 :] <- (int[] 5 6)}
(check-equal? (vector->list e) '(0 7 8 5 6))
{e[: 2] <- (vector 1 2 3)} ; from a vector
(check-equal? (vector->list e) '(1 2 8 5 6))
{e[:] <- (int[] 4 4 4)}
(check-equal? (vector->list e) '(4 4 4 5 6))
{e[1 : 3] <- b[3 :]} ; a slice of an other array
(check-equal? (vector->list e) '(4 40 50 5 6))
(define ds ::double[] (double[] 0.0 0.0))
{ds[:] <- (vector 1.5 2.5)}
(check-true (= (ds 1) 2.5)) ; = : a double of Java is not equal? to a flonum of Kawa
(check-exn exn? (lambda () {e[4 :] <- (int[] 1 2)})) ; beyond the end : the error of Java

;; an array of strings , an array of arrays
(define s ::String[] (String[] "x" "y"))
(check-equal? (s 1) "y")
(define m ::int[][] (int[][] (int[] 1 2) (int[] 3 4)))
(check-equal? ((m 1) 0) 3)
(check-equal? {m[1 0]} 3)
{m[0 1] <- 7}
(check-equal? {m[0 1]} 7)
(define m3 ::int[][][] (int[][][] (int[][] (int[] 1 2) (int[] 3 4))))
(check-equal? {m3[0 1 0]} 3)
{m3[0 1 0] <- 8}
(check-equal? {m3[0 1 0]} 8)
(define strs ::String[] (String[] "a" "b"))
{strs[1] <- "c"}
(check-equal? {strs[1]} "c")

;; a generic type
(define l ::java.util.List[String] (java.util.ArrayList))
(l:add "z")
(check-equal? (l:get 0) "z")

;; an empty x[] in { } is the type too
(define t {int[]})
(check-true (eq? t int[]))

KAWA-MODE-OFF

;; outside the mode of Kawa , [ ] are parentheses (unchanged)
(check-equal? (let ([x 1]) x) 1)
