#!/usr/bin/env kawa
;; curly-infix2prefix4kawa.scm

;; Kawa Scheme version

;; The converter of Scheme+ for Kawa : reads a program written in Scheme+ (curly infix , SRFI 105) and writes it in
;; prefix Scheme for Kawa , on the standard output.
;;
;; kawa curly-infix2prefix4kawa.scm [options] file2parse.scm > file.scm
;;
;; options :
;;   --kawa    : the square brackets alone ([ ... ] not after an expression) have the meaning of Kawa in the whole file
;;               (a vector [1 2 3] , a range [1 <: 7]) ; without it they are parentheses , as in Racket and Guile ; the
;;               pragmas KAWA-MODE-ON / KAWA-MODE-OFF do it by region
;;   --verbose : information on the standard error
;;   --help
;;
;; The libraries of Scheme+ for Kawa must be compiled first (kawa -C) : the macros of Scheme+ read their data at
;; expansion time , Kawa does not give them from the sources.
;; Translated from curly-infix2prefix4guile.scm of Scheme+ for Guile. The type annotation pass is not yet available in
;; Kawa : a file with ANNOTATION-ON is converted without it.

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


(import (SRFI-105 SRFI-105-curly-infix)
	(only (SRFI-105 annot-off) remove-annotation-markers)
	(SRFI-105 parser-common)
	(only (Scheme+ parser-declarations) verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(only (Scheme+ care-of-quotes) process-care-of-quotes))

(define version "17.3") ; the version of SRFI 105 for Racket that this parser follows
(define scheme+-version "20.6")

(define stderr (current-error-port))
(define stdout (current-output-port))

(define verbose #f)
(define kawa-option #f) ; --kawa : the square brackets alone have the meaning of Kawa in the whole file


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


;; ---------- the conversion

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

;; the forms of the file , without the pragmas of the top level (dropped , they act on the rest of the file)
(define (read-forms in src)
  (let loop ((acc '()))
    (define result (curly-infix-read in src))
    (cond ((eof-object? result) (reverse acc))
	  ((read-was-a-datum-comment?) (loop acc)) ; #;<datum> at the top level : dropped
	  ((begin
	     (process-annotation-pragma result)
	     (or (process-strict-pragma result) ; BEGIN-STRICT-SRFI-105-REGION / END-STRICT-SRFI-105-REGION
		 (process-kawa-mode-pragma result) ; KAWA-MODE-ON / KAWA-MODE-OFF : the rest of the file
		 (verify-if-declaration-for-parser-then-store-it result))) ; a declaration of postfix operators
	   (loop acc))
	  (else (loop (cons result acc))))))

(define (file->string src)
  (call-with-input-file src
    (lambda (port)
      (let loop ((acc '()))
	(let ((s (read-string 65536 port)))
	  (if (eof-object? s)
	      (apply string-append (reverse acc))
	      (loop (cons s acc))))))))

(define (convert-file src)
  (set-annot-flag! #f) ; the pragmas act only on the file where they are written
  (set-annot-on-read! #f)
  (reset-srfi-strict!)
  (reset-declarations-for-parser!)
  (set-kawa-mode! kawa-option)
  (when verbose
    (display (string-append "SRFI 105 Curly Infix v" version " for Scheme+ v" scheme+-version " (Kawa) by Damien Mattei.")
	     stderr)
    (newline stderr)
    (display "(based on code from David A. Wheeler and Alan Manuel K. Gloria.)" stderr) (newline stderr) (newline stderr))
  (let* ((text (file->string src)))
    (call-with-values (lambda () (skip-header text))
      (lambda (code flag-r6rs)
	(let ((in (open-input-string code)))
	  (set-port-line! in (count-lines (substring text 0 (- (string-length text) (string-length code)))))
	  (if flag-r6rs
	      (let ((result (curly-infix-read in src)))
		(when (eof-object? result)
		  (error "ERROR: EOF : End Of File : " result))
		(display ";; #!r6rs") (newline) ; Kawa does not read the directive #!r6rs
		(write-code (remove-annotation-markers result) stdout))
	      (let ((result (read-forms in src)))
		(when (null? result)
		  (error "ERROR: Empty program."))
		(when (get-annot-on-read)
		  (display "curly-infix2prefix4kawa.scm : warning : ANNOTATION-ON : the type annotation pass is not yet available in Kawa , the file is converted without it" stderr)
		  (newline stderr))
		(let ((converted (annotate-or-remove-types (process-care-of-quotes result) #f)))
		  (check-assignments converted "curly-infix2prefix4kawa.scm")
		  (for-each (lambda (expr) (write-code expr stdout))
			    converted)))))))))

(define (main args)
  (define options args)
  (when (member "--help" options)
    (display "curly-infix2prefix4kawa.scm documentation:") (newline) (newline)
    (display "kawa curly-infix2prefix4kawa.scm [options] file2parse.scm") (newline)
    (newline)
    (display "options:") (newline) (newline)
    (display "  --kawa : the square brackets alone have the meaning of Kawa in the whole file (a vector [1 2 3] , a range") (newline)
    (display "           [1 <: 7]) ; else they are parentheses ; KAWA-MODE-ON / KAWA-MODE-OFF in the file : by region") (newline) (newline)
    (display "  --verbose : display information on stderr") (newline) (newline)
    (exit 0))
  (when (member "--verbose" options)
    (set! verbose #t))
  (when (member "--kawa" options)
    (set! kawa-option #t))
  (when (null? options)
    (display "curly-infix2prefix4kawa.scm : a file name is needed (see --help)" stderr) (newline stderr)
    (exit 1))
  (let ((file-name (car (reverse options))))
    (when (string-prefix? "--" file-name)
      (error "filename start with -- ,this is confusing with options."))
    (call-with-big-stack (lambda () (convert-file file-name)))))

(main (cdr (command-line)))
