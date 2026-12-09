#!/usr/bin/env kawa
;; sweet-infix2prefix4kawa.scm

;; Kawa Scheme version

;; The converter of Scheme+ for Kawa for the sweet-expressions (SRFI 110) : reads a program written in Scheme+ with the
;; indentation instead of the parenthesis (sweet-expressions , with curly infix and neoteric expressions) and writes it
;; in prefix Scheme for Kawa , on the standard output.
;;
;; kawa sweet-infix2prefix4kawa.scm [options] file2parse.scm > file.scm
;;
;; options :
;;   --kawa    : the square brackets alone ([ ... ] not after an expression) have the meaning of Kawa in the whole file
;;               (a vector [1 2 3] , a range [1 <: 7]) ; without it they are parentheses ; the pragmas KAWA-MODE-ON /
;;               KAWA-MODE-OFF written alone at the top level of the file do it for the rest of the file
;;   --verbose : information on the standard error
;;   --help
;;
;; The libraries of Scheme+ for Kawa must be compiled first (kawa -C) : the macros of Scheme+ read their data at
;; expansion time , Kawa does not give them from the sources.
;; Translated from sweet-infix2prefix4guile.scm of Scheme+ for Guile. As specified by SRFI 110 , a directive written
;; alone at the beginning of a line changes the reading from the next datum : #!curly-infix , #!sweet , #!no-sweet (the
;; read of Kawa). A file with ANNOTATION-ON is converted with the type annotation , as curly-infix2prefix4kawa.scm.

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


(import (SRFI-110 kernel)
	;; the mode of the square brackets of Kawa , shared by the readers of SRFI 105 and SRFI 110
	(only (SRFI-105 SRFI-105-curly-infix) set-kawa-mode! process-kawa-mode-pragma)
	(only (SRFI-105 annot+) remove-annotation-markers)
	(SRFI-105 parser-common)
	(only (Scheme+ parser-declarations) verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(only (Scheme+ care-of-quotes) process-care-of-quotes)
	(SRFI-105 kawa-writer)) ; the writer of the converted code , the big stack (shared with curly-infix2prefix4kawa.scm)

(define version "3.4") ; the version of SRFI 110 for Racket that this parser follows
(define scheme+-version "21.1.1")

(define stderr (current-error-port))
(define stdout (current-output-port))

(define verbose #f)
(define kawa-option #f) ; --kawa : the square brackets alone have the meaning of Kawa in the whole file


;; ---------- the conversion

;; the forms of the file , without the pragmas of the top level (dropped , they act on the rest of the file)
(define (read-forms in src)
  (let loop ((acc '()))
    ;; the directives #!curly-infix , #!sweet , #!no-sweet of SRFI 110 change the reader of the file from the next datum
    (define result (read-with-directives in src))
    (cond ((eof-object? result) (reverse acc))
	  ((begin
	     (process-annotation-pragma result) ; ANNOTATION-ON / ANNOTATION-OFF : stay in the code as markers of region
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
  (enable-sweet) ; SRFI 110 : a file starts in the indentation (sweet-expression) mode
  (when verbose
    (display (string-append "SRFI 110 Curly Infix , Neoteric and Sweet expressions v" version " for Scheme+ v"
			    scheme+-version " (Kawa) by Damien Mattei.")
	     stderr)
    (newline stderr)
    (display "(based on code from David A. Wheeler and Alan Manuel K. Gloria.)" stderr) (newline stderr) (newline stderr))
  (let* ((text (file->string src)))
    (call-with-values (lambda () (skip-header text))
      (lambda (code flag-r6rs)
	(let ((in (open-input-string code)))
	  (set-port-line! in (count-lines (substring text 0 (- (string-length text) (string-length code)))))
	  (if flag-r6rs
	      (let ((result (read-with-directives in src)))
		(when (eof-object? result)
		  (error "ERROR: EOF : End Of File : " result))
		(display ";; #!r6rs") (newline) ; Kawa does not read the directive #!r6rs
		(write-code (remove-annotation-markers result) stdout))
	      (let ((result (read-forms in src)))
		(when (null? result)
		  (error "ERROR: Empty program."))
		(when verbose
		  (display "type annotation : " stderr) (display (if (get-annot-on-read) "on" "off") stderr)
		  (newline stderr))
		;; the type annotation when a pragma ANNOTATION-ON has been read in the file
		(let ((converted (annotate-or-remove-types (process-care-of-quotes result) (get-annot-on-read))))
		  (check-assignments converted "sweet-infix2prefix4kawa.scm")
		  (for-each (lambda (expr) (write-code expr stdout))
			    converted)))))))))

(define (main args)
  (define options args)
  (when (member "--help" options)
    (display "sweet-infix2prefix4kawa.scm documentation:") (newline) (newline)
    (display "kawa sweet-infix2prefix4kawa.scm [options] file2parse.scm") (newline)
    (newline)
    (display "options:") (newline) (newline)
    (display "  --kawa : the square brackets alone have the meaning of Kawa in the whole file (a vector [1 2 3] , a range") (newline)
    (display "           [1 <: 7]) ; else they are parentheses ; KAWA-MODE-ON / KAWA-MODE-OFF at the top level : the rest") (newline)
    (display "           of the file") (newline) (newline)
    (display "  --verbose : display information on stderr") (newline) (newline)
    (exit 0))
  (when (member "--verbose" options)
    (set! verbose #t))
  (when (member "--kawa" options)
    (set! kawa-option #t))
  (when (null? options)
    (display "sweet-infix2prefix4kawa.scm : a file name is needed (see --help)" stderr) (newline stderr)
    (exit 1))
  (let ((file-name (car (reverse options))))
    (when (string-prefix? "--" file-name)
      (error "filename start with -- ,this is confusing with options."))
    (call-with-big-stack (lambda () (convert-file file-name)))))

(main (cdr (command-line)))
