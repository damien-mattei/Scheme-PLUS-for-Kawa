;; kawa-writer.scm

;; Kawa Scheme version

;; The writer of the converted code of the converters of Scheme+ for Kawa (curly-infix2prefix4kawa.scm ,
;; sweet-infix2prefix4kawa.scm) , and the thread with a big stack where they run.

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


(define-library (SRFI-105 kawa-writer)

  (import (kawa base)
	  (only (SRFI-105 SRFI-105-curly-infix) bar-symbol-written-with-bars?))

  (export symbol-text write-code call-with-big-stack line-width)

  (begin

;; ---------- the writer of the converted code
;;
;; Kawa reads again what is written : the symbols are written as they are (a:b , name: , :: , <+ ...) , as written in the
;; source , so that Kawa reads them as it would read the source (a member access , a keyword , a type ...) ; the write of
;; Kawa writes some of them between | | (|+>|) , and |a:b| would be a symbol , no more an access. A symbol is written
;; between | | only when it can not be read as a symbol (a space , a parenthesis , a quote , a number ...).

(define (symbol-text s)
  (define str (symbol->string s))
  (define (special-char? c) (memv c '(#\space #\tab #\newline #\( #\) #\[ #\] #\{ #\} #\" #\; #\' #\` #\, #\| #\\)))
  (define (has-char? p?) (let loop ((i 0)) (and (< i (string-length str)) (or (p? (string-ref str i)) (loop (+ i 1))))))
  (cond ((string=? str "") "||")
	;; a symbol written between bars in the source (|exn:fail?|) : again between bars , Kawa would read exn:fail? as
	;; an access to a member
	((and (bar-symbol-written-with-bars? s) (not (has-char? (lambda (c) (memv c '(#\| #\\))))))
	 (string-append "|" str "|"))
	;; a | or a \ in the name : each special character escaped by \ (between | | a | would end the name : the
	;; symbol || written |||| would be read as the empty symbol)
	((has-char? (lambda (c) (memv c '(#\| #\\))))
	 (let ((out (open-output-string)))
	   (string-for-each (lambda (c) (when (special-char? c) (write-char #\\ out)) (write-char c out)) str)
	   (get-output-string out)))
	((or (has-char? special-char?)
	     (string->number str)
	     (char=? (string-ref str 0) #\#)
	     ;; a symbol that ends with a colon (the operators =: and +:) : Kawa would read a keyword
	     (and (> (string-length str) 1) (char=? (string-ref str (- (string-length str) 1)) #\:)))
	 (string-append "|" str "|"))
	(else str)))

;; the prefixes of the quoting forms : (quote x) -> 'x ...
(define quote-prefixes
  '((quote . "'") (quasiquote . "`") (unquote . ",") (unquote-splicing . ",@")
    (syntax . "#'") (quasisyntax . "#`") (unsyntax . "#,") (unsyntax-splicing . "#,@")))

(define (quote-form? x)
  (and (pair? x) (symbol? (car x)) (assq (car x) quote-prefixes)
       (pair? (cdr x)) (null? (cddr x))))

;; x on one line
(define (flat x)
  (let ((port (open-output-string)))
    (write-flat x port)
    (get-output-string port)))

(define (write-flat x port)
  (cond ((keyword? x) (write x port)) ; a keyword of Kawa : name:
	((symbol? x) (display (symbol-text x) port))
	((quote-form? x)
	 (display (cdr (assq (car x) quote-prefixes)) port)
	 (write-flat (cadr x) port))
	((pair? x)
	 (display "(" port)
	 (let loop ((l x) (first #t))
	   (cond ((null? l))
		 ((pair? l)
		  (unless first (display " " port))
		  (write-flat (car l) port)
		  (loop (cdr l) #f))
		 (else (display " . " port) (write-flat l port))))
	 (display ")" port))
	((vector? x)
	 (display "#" port)
	 (write-flat (vector->list x) port))
	(else (write x port))))

(define line-width 120)

;; x indented at the column col : on one line when it fits , else the head and its first argument on the first line ,
;; the other elements one by line , indented by 2
(define (write-pretty x col port)
  (define s (flat x))
  (cond ((or (<= (+ col (string-length s)) line-width)
	     (not (list? x))
	     (null? x)
	     (quote-form? x))
	 (display s port))
	(else
	 (display "(" port)
	 (let* ((head (car x))
		(head-text (flat head))
		(rest (cdr x)))
	   (write-pretty head (+ col 1) port)
	   (let ((indent (+ col 2)))
	     ;; the first argument after the head when it fits (define (f x) , let ((... , if test)
	     (when (and (symbol? head) (pair? rest)
			(<= (+ col 2 (string-length head-text) (string-length (flat (car rest)))) line-width))
	       (display " " port)
	       (write-pretty (car rest) (+ col 2 (string-length head-text)) port)
	       (set! rest (cdr rest)))
	     (for-each (lambda (e)
			 (newline port)
			 (display (make-string indent #\space) port)
			 (write-pretty e indent port))
		       rest))
	   (display ")" port)))))

(define (write-code x port)
  (write-pretty x 0 port)
  (newline port))


;; the reader is recursive (an element of a list , then the rest) : the stack of the main thread of the JVM is too small
;; for a big file ; the conversion runs in a thread with a stack of 1 GB , an error is raised again in the main thread
(define (call-with-big-stack thunk)
  (define error-raised #f)
  (define thread
    (java.lang.Thread #!null
		      (runnable (lambda () (guard (e (#t (set! error-raised e))) (thunk))))
		      "curly-infix2prefix4kawa"
		      (* 1024 1024 1024)))
  (thread:start)
  (thread:join)
  (when error-raised (raise error-raised)))

    )) ; end library
