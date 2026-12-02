;; annot-off.scm

;; Kawa Scheme version

;; The converter of Scheme+ for Kawa without the type annotation pass : the pass (annot+ of Scheme+ for Racket and for
;; Guile) is not yet ported to Kawa. This library gives what the converter needs when the annotation is off : the
;; removal of the type forms and of the pragmas ANNOTATION-ON / ANNOTATION-OFF (the same procedures as annot+). A file
;; with ANNOTATION-ON is converted without annotation (the converter writes a warning).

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


(define-library (SRFI-105 annot-off)

  (import (kawa base)
	  (only (Scheme+ operators) quote-or-quasi? SYNTAX-QUOTE-op?)
	  (only (Scheme+ type) is-type-expression?)
	  (only (Scheme+ source-locations) link-cell! link-form!))

  (export annot init-annot-data
	  remove-types-and-annotation-markers remove-annotation-markers
	  insert-top-level-markers-in-module)


  ;; the annotation pass : not yet in Kawa
  (define (annot . args)
    (error "annot : the type annotation pass is not yet available in Scheme+ for Kawa"))

  (define (init-annot-data . args) #!void)

  ;; s without the expressions satisfying p? (the type forms)
  (define (remove-expr s p?)
    (cond ((pair? s)
	   (if (p? (car s))
	       (link-form! (remove-expr (cdr s) p?) s)
	       (link-cell! (cons (remove-expr (car s) p?)
				 (remove-expr (cdr s) p?))
			   s)))
	  (else s)))

  (define (annotation-marker? s)
    (or (eq? s 'ANNOTATION-ON)
	(eq? s 'ANNOTATION-OFF)))

  ;; s without the pragmas ANNOTATION-ON / ANNOTATION-OFF (not in the quoted data)
  (define (remove-annotation-markers s)
    (cond ((not (pair? s)) s)
	  ((or (quote-or-quasi? (car s))
	       (SYNTAX-QUOTE-op? (car s)))
	   s)
	  ((annotation-marker? (car s))
	   (link-form! (remove-annotation-markers (cdr s)) s))
	  (else
	   (link-cell! (cons (remove-annotation-markers (car s))
			     (remove-annotation-markers (cdr s)))
		       s))))

  (define (remove-types-and-annotation-markers s)
    (remove-annotation-markers (remove-expr s is-type-expression?)))

  ;; for the annotation pass only (the markers of the regions in a module form) : without it , the forms as they are
  ;; (the markers are removed by remove-types-and-annotation-markers)
  (define (insert-top-level-markers-in-module forms) forms)

  ) ; end library
