;; kawa-compat.scm

;; Kawa Scheme version

;; The modules of Scheme+ for Kawa are translated from Scheme+ for Guile , itself translated from Scheme+ for Racket.
;; This library gives them the few forms and procedures of racket/base and of Guile they use and that Kawa does not
;; have :
;;
;; - the procedures of racket/base missing in Kawa (add1 , sub1 , void , rest , empty? , displayln , printf , ...) ;
;; - the hash tables with the Racket names (make-hash , hash-ref with a default that can be a procedure , hash-set! ,
;;   hash-has-key? , hash-keys) , on the hash tables of SRFI 69 ;
;; - the exceptions of Racket (with-handlers , exn:fail? , exn-message) , on guard ;
;; - the syntax procedures of Racket used by the parser (syntax? , syntax-e , syntax->list , raise-syntax-error) ;
;; - the regular expressions of Racket (regexp , regexp-match) , on java.util.regex ;
;; - the flonum and fixnum operations with their Racket names (fl+ , fx< , ...) : Kawa has neither (rnrs arithmetic
;;   flonums) nor (rnrs arithmetic fixnums) , they are the generic operations ;
;; - rec (SRFI 31 , not in Kawa) , λ and define-syntax-rule (in Guile , not in Kawa) ;
;; - substring with an optional end (as in Racket and Guile : Kawa requires the end) ;
;; - quote-syntax (Racket , Guile) : the syntax object of a datum.
;;
;; Kawa has already (not given here) : when , unless , cond , case and do with internal definitions in their bodies ,
;; let-values , format (with #f it returns a string) , the bitwise operations , string->keyword , array-ref and
;; array-set! of SRFI 25 (indexes in a vector or not) , and the names of SRFI 1 (first ... , last , every , any , fold) ,
;; imported from (srfi 1) by the modules that use them.
;;
;; The name exn:fail? has a colon inside : Kawa reads a:b as an access to a member , the name is written |exn:fail?| .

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


(define-library (Scheme+ kawa-compat)

  (import (except (kawa base) substring)
	  (rename (only (kawa base) substring) (substring kawa-substring))
	  (only (srfi 1) fold every any cons*)
	  (srfi 69))

  (export add1 sub1 void void? rest empty empty? displayln printf eprintf fprintf
	  make-hash hash? hash-ref hash-set! hash-has-key? hash-keys
	  with-handlers |exn:fail?| exn-message
	  syntax? syntax-e syntax->list raise-syntax-error
	  regexp regexp-match
	  port-next-location raise-read-error raise-read-eof-error open-output-nowhere
	  foldl for/fold list* andmap ormap bytes?
	  rec λ define-syntax-rule quote-syntax substring double->flonum long->integer
	  fl+ fl- fl* fl/ fl< fl> fl<= fl>= fl= flabs flsqrt flexp fllog flsin flcos fltan flatan flexpt flmin flmax
	  flfloor flceiling flround fltruncate
	  flonum? ->fl fx->fl
	  fx+ fx- fx* fxquotient fxremainder fxmodulo fxnot fx< fx> fx<= fx>= fx= fxabs fxmin fxmax
	  fixnum?)


  ;; ---------- forms

  ;; (rec (name . formals) body ...) and (rec name expr) of SRFI 31
  (define-syntax rec
    (syntax-rules ()
      ((_ (name . formals) body ...) (letrec ((name (lambda formals body ...))) name))
      ((_ name expr) (letrec ((name expr)) name))))

  ;; λ is lambda , as in Racket and Guile
  (define-syntax λ
    (syntax-rules ()
      ((_ formals body ...) (lambda formals body ...))))

;; (quote-syntax datum) : the syntax object of datum , as in Racket and Guile
  (define-syntax quote-syntax
    (syntax-rules ()
      ((_ datum) (syntax datum))))

  ;; (define-syntax-rule (name . pattern) template) , as in Racket and Guile
  (define-syntax define-syntax-rule
    (syntax-rules ()
      ((_ (name . pattern) template)
       (define-syntax name
	 (syntax-rules ()
	   ((_ . pattern) template))))))


  ;; ---------- procedures of racket/base

  (define (add1 x) (+ x 1))
  (define (sub1 x) (- x 1))
  ;; the value of (if #f #f) in Kawa. The return type Object : without it Kawa infers the type void , and a variable that
  ;; receives (void) holds #!null
  (define (void . args) ::java.lang.Object #!void)
  (define (void? x) (eq? x #!void))
  (define (rest lst) (cdr lst))
  (define-early-constant empty '())
  (define (empty? x) (null? x))
  (define (displayln x . port) (apply display x port) (apply newline port))

  ;; Racket format : (format form v ...) returns a string ; the format of Kawa with #f does it
  (define (printf form . args) (display (apply format #f form args)))
  (define (eprintf form . args) (display (apply format #f form args) (current-error-port)))
  (define (fprintf port form . args) (display (apply format #f form args) port))


  ;; ---------- hash tables : make-hash is an equal?-based mutable table as in Racket ; the default of hash-ref is
  ;; called when it is a procedure

  (define (make-hash . assocs)
    (define h (make-hash-table equal?))
    (when (pair? assocs)
      (for-each (lambda (p) (hash-table-set! h (car p) (cdr p))) (car assocs)))
    h)

  (define (hash? x) (hash-table? x))

  (define (hash-ref h key . default)
    (hash-table-ref h key
		    (lambda ()
		      (cond ((null? default) (error "hash-ref: no value found for key" key))
			    ((procedure? (car default)) ((car default)))
			    (else (car default))))))

  (define (hash-set! h key value) (hash-table-set! h key value))
  (define (hash-has-key? h key) (hash-table-exists? h key))
  (define (hash-keys h) (hash-table-keys h))


  ;; ---------- exceptions : (with-handlers ((predicate handler) ...) body ...) of Racket ; the guard of Kawa catches
  ;; the errors of Scheme and the exceptions of Java

  (define-syntax with-handlers
    (syntax-rules ()
      ((_ ((pred handler) ...) body ...)
       (call-with-handlers (list (cons pred handler) ...) (lambda () body ...)))))

  (define (call-with-handlers handlers thunk)
    (guard (e (#t (let loop ((hs handlers))
		    (cond ((null? hs) (raise e))
			  (((caar hs) e) ((cdar hs) e))
			  (else (loop (cdr hs)))))))
      (thunk)))

  ;; every error is an exn:fail of Racket
  (define (|exn:fail?| e) #t)

  (define (exn-message e)
    (cond ((error-object? e) (error-object-message e))
	  ((java.lang.Throwable? e) ((as java.lang.Throwable e):getMessage))
	  (else (format #f "~a" e))))


  ;; ---------- syntax : in Kawa the pattern variables are often plain data (symbols , pairs) , the syntax objects are
  ;; the kawa.lang.SyntaxForm

  (define (syntax? x) (kawa.lang.SyntaxForm? x))

  ;; syntax-e : the datum of an identifier or of a literal (the parser uses it only on them)
  (define (syntax-e s) (if (syntax? s) (syntax->datum s) s))

  ;; syntax->list : the list of the syntax objects of a syntax list , #f when it is not a list
  (define (syntax->list s)
    (if (syntax? s)
	(syntax-case s () ((x ...) #'(x ...)) (_ #f))
	(and (list? s) s)))

  ;; (raise-syntax-error name message [expr [sub-expr]])
  (define (raise-syntax-error name message . exprs)
    (apply error (string-append (format #f "~a: " name) message)
	   (map (lambda (x) (if (syntax? x) (syntax->datum x) x)) exprs)))


  ;; ---------- regular expressions : (regexp-match (regexp str) s) gives the list of the matched strings or #f

  (define (regexp str) (java.util.regex.Pattern:compile str))

  (define (regexp-match rx s)
    (let* ((pattern ::java.util.regex.Pattern (if (string? rx) (regexp rx) rx))
	   (m ::java.util.regex.Matcher (pattern:matcher (as java.lang.CharSequence s))))
      (and (m:find)
	   (let loop ((i ::int (m:groupCount)) (acc '()))
	     (if (< i 0)
		 acc
		 (loop (- i 1) (cons (let ((g (m:group i))) (and g (string-copy g))) acc)))))))


  ;; ---------- ports and errors of the reader

  ;; (port-next-location port) gives the line (from 1) , the column (from 0) and the position as in Racket ; Kawa
  ;; counts the lines from 0 and does not give the position : #f
  (define (port-next-location port)
    (values (+ 1 (port-line port)) (port-column port) #f))

  ;; errors of the reader (syntax/readerr of Racket)
  (define (raise-read-error message source line column position span . rest)
    (error (string-append (if source (format #f "~a:~a:~a: " source line column) "") message)))
  (define (raise-read-eof-error message source line column position span)
    (error (string-append (if source (format #f "~a:~a:~a: " source line column) "") message)))

  ;; an output port that forgets what it receives
  (define (open-output-nowhere) (open-output-string))


;; (substring s start [end]) : the end is optional , as in Racket and Guile
  (define (substring s start #!optional (end (string-length s))) (kawa-substring s start end))


  ;; ---------- lists and predicates

  (define-alias foldl fold) ; (foldl proc init lst) , proc receives the element then the accumulator , as fold of SRFI 1
  (define-alias list* cons*)
  (define-alias andmap every)
  (define-alias ormap any)
  (define (bytes? x) (bytevector? x))

  ;; (for/fold ((acc init)) ((e lst)) body ...) : the only form of for/fold used , one accumulator and one list
  (define-syntax for/fold
    (syntax-rules ()
      ((_ ((acc init)) ((e lst)) body ...)
       (fold (lambda (e acc) body ...) init lst))))


  ;; The aliases are define-alias : Kawa does not initialize the variables of a library at compile time , when the
  ;; macros of Scheme+ run (an alias , like a procedure , is available)

  ;; ---------- flonums and fixnums with the names of racket/flonum and racket/fixnum : the generic operations of Kawa

  (define-alias fl+ +)
  (define-alias fl- -)
  (define-alias fl* *)
  (define-alias fl/ /)
  (define-alias fl< <)
  (define-alias fl> >)
  (define-alias fl<= <=)
  (define-alias fl>= >=)
  (define-alias fl= =)
  (define-alias flabs abs)
  (define-alias flsqrt sqrt)
  (define-alias flexp exp)
  (define-alias fllog log)
  (define-alias flsin sin)
  (define-alias flcos cos)
  (define-alias fltan tan)
  (define-alias flatan atan)
  (define-alias flexpt expt)
  (define-alias flmin min)
  (define-alias flmax max)
  (define-alias flfloor floor)
  (define-alias flceiling ceiling)
  (define-alias flround round)
  (define-alias fltruncate truncate)
  (define (flonum? x) (and (real? x) (inexact? x)))
  (define (->fl x) (exact->inexact x))
  (define (fx->fl x) (exact->inexact x))

  ;; the boxes of the type annotation (SRFI-105/kawa-types.scm) : a primitive double or long of the typed code made a
  ;; number of Kawa (gnu.math.DFloNum , gnu.math.IntNum) where a value of Scheme is needed. A java.lang.Double is not
  ;; equal? to the flonums of Kawa , a java.lang.Long not always an exact integer for its procedures. The result is
  ;; declared Object : with the static type DFloNum , Kawa would compile the generic arithmetic that follows on
  ;; primitive doubles , and make java.lang.Double again.
  (define (double->flonum d ::double) ::java.lang.Object (gnu.math.DFloNum:make d))
  (define (long->integer l ::long) ::java.lang.Object (gnu.math.IntNum:make l))

  (define-alias fx+ +)
  (define-alias fx- -)
  (define-alias fx* *)
  (define-alias fxquotient quotient)
  (define-alias fxremainder remainder)
  (define-alias fxmodulo modulo)
  (define-alias fxnot bitwise-not)
  (define-alias fx< <)
  (define-alias fx> >)
  (define-alias fx<= <=)
  (define-alias fx>= >=)
  (define-alias fx= =)
  (define-alias fxabs abs)
  (define-alias fxmin min)
  (define-alias fxmax max)

  ;; a fixnum of Racket CS : an exact integer of 61 bits
  (define (fixnum? x) (and (exact-integer? x) (<= -1152921504606846976 x 1152921504606846975)))

  ) ; end library
