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
;; Translated from curly-infix2prefix4guile.scm of Scheme+ for Guile. A file with ANNOTATION-ON is converted with the
;; type annotation (SRFI-105/annot+.scm , as Racket) and its final pass for Kawa (SRFI-105/kawa-types.scm : the
;; declarations ::double ::long ::vector , ::int on request by (type int i)).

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
	(only (SRFI-105 annot+) remove-annotation-markers)
	(SRFI-105 parser-common)
	(only (Scheme+ parser-declarations) verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(only (Scheme+ care-of-quotes) process-care-of-quotes)
	(SRFI-105 kawa-writer)) ; the writer of the converted code , the big stack (shared with sweet-infix2prefix4kawa.scm)

(define version "17.3") ; the version of SRFI 105 for Racket that this parser follows
(define scheme+-version "21.1.1")

(define stderr (current-error-port))
(define stdout (current-output-port))

(define verbose #f)
(define kawa-option #f) ; --kawa : the square brackets alone have the meaning of Kawa in the whole file


;; ---------- the conversion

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
		;; the type annotation when a pragma ANNOTATION-ON has been read in the file
		(let ((converted (annotate-or-remove-types (process-care-of-quotes result) (get-annot-on-read))))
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
