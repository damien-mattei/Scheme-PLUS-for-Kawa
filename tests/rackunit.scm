;; rackunit.scm

;; Kawa Scheme version

;; The checks of rackunit (Racket) used by the tests of Scheme+ , written with SRFI 64 , and the few procedures of
;; racket/base that the tests use. Translated from tests/rackunit.scm of Scheme+ for Guile.
;; The names exn:fail? ... have a colon inside : Kawa reads a:b as an access to a member , they are written |exn:fail?|.

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


(define-library (tests rackunit)

  (import (except (kawa base) test-begin) ; Kawa has test-begin in (kawa base) : the one of SRFI 64
	  (srfi 64)
	  (only (Scheme+ kawa-compat) displayln void void? foldl flonum? fixnum?))

  (export check-equal? check-not-equal? check-eq? check-eqv? check-true check-false check-not-false check-pred
	  check-= check-exn check-not-exn
	  |exn:fail?| |exn:fail:contract?| |exn:fail:syntax?| |exn:fail:contract:divide-by-zero?|
	  struct displayln void void? sqr build-vector foldl flonum? fixnum?
	  test-begin test-end)

  (define-syntax check-equal?
    (syntax-rules ()
      ((_ actual expected) (test-equal expected actual))
      ((_ actual expected message) (test-equal message expected actual))))

  (define-syntax check-not-equal?
    (syntax-rules ()
      ((_ actual expected . message) (test-assert (not (equal? actual expected))))))

  (define-syntax check-eq?
    (syntax-rules ()
      ((_ actual expected . message) (test-eq expected actual))))

  (define-syntax check-eqv?
    (syntax-rules ()
      ((_ actual expected . message) (test-eqv expected actual))))

  (define-syntax check-true
    (syntax-rules ()
      ((_ expr . message) (test-eq #t expr))))

  (define-syntax check-false
    (syntax-rules ()
      ((_ expr . message) (test-eq #f expr))))

  (define-syntax check-not-false
    (syntax-rules ()
      ((_ expr . message) (test-assert expr))))

  (define-syntax check-pred
    (syntax-rules ()
      ((_ pred expr . message) (test-assert (pred expr)))))

  (define-syntax check-=
    (syntax-rules ()
      ((_ actual expected epsilon . message) (test-approximate expected actual epsilon))))

  ;; Kawa : guard catches the errors of Scheme and the exceptions of Java (Guile : catch)
  (define-syntax check-exn
    (syntax-rules ()
      ((_ predicate thunk . message)
       (test-assert (guard (e (#t #t)) (thunk) #f)))))

  (define-syntax check-not-exn
    (syntax-rules ()
      ((_ thunk . message)
       (test-assert (guard (e (#t #f)) (thunk) #t)))))

  ;; every error is an exn:fail of Racket
  (define (|exn:fail?| e) #t)
  (define (|exn:fail:contract?| e) #t)
  (define (|exn:fail:syntax?| e) #t)
  (define (|exn:fail:contract:divide-by-zero?| e) #t)

  ;; (struct name (field ...) option ...) of Racket : a record type with name? and name-field
  (define-syntax struct
    (lambda (stx)
      (syntax-case stx ()
	((_ name (field ...) option ...)
	 (let* ((n (symbol->string (syntax->datum #'name)))
		(make-id (lambda (str) (datum->syntax #'name (string->symbol str)))))
	   (with-syntax ((type (make-id (string-append "<" n ">")))
			 (pred (make-id (string-append n "?")))
			 ((accessor ...) (map (lambda (f) (make-id (string-append n "-" (symbol->string (syntax->datum f)))))
					      #'(field ...))))
	     #'(define-record-type type (name field ...) pred (field accessor) ...)))))))

  (define (sqr x) (* x x))

  (define (build-vector n f)
    (let ((v (make-vector n)))
      (do ((i 0 (+ i 1))) ((= i n) v)
	(vector-set! v i (f i)))))

  ) ; end library
