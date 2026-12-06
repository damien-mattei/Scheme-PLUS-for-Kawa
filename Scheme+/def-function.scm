;; Translated from Scheme+ for Guile (def-function.scm) for Kawa.

;; Translated from Scheme+ for Racket (def-function.rkt) for Guile.


;; This file is part of Scheme+

;; Copyright 2021-2025 Damien MATTEI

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



;; for internal use only , see def for the extern use

(define-library (Scheme+ def-function)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat)
	(Scheme+ return))

  (export
	def
	return
	return-rec)


	
	
	
	  




;; Welcome to DrRacket, version 8.14 [cs].
;; Language: racket, with debugging; memory limit: 8192 MB.
;; > (require Scheme+/def-function)
;; > (def (foo) (display "hello") (newline) (return) (display "world") (newline))
;; > (foo)
;; hello
;; > (return)
;; return: can only be used inside def


;; scheme@(guile-user)> (def (foo) (when #t (return "hello") "bye"))
;; scheme@(guile-user)> (foo)
;;  "hello"

;; (def x)

;;(define return '()) ;; for debug of Typed Racket


;;(def (foo) (return 1 2 3))

;; (foo)
;; 1
;; 2
;; 3

;; list of the arguments from the formals of a procedure
;; (formals->list (a b)) -> (cons a (cons b '()))
;; (formals->list (a b . L)) -> (cons a (cons b L))
;; (formals->list L) -> L
(define-syntax formals->list

  (syntax-rules ()

    ((_ ()) '())
    ((_ (a . rest)) (cons a (formals->list rest)))
    ((_ r) r)))


(define-syntax def

  (lambda (stx)
    
      (syntax-case stx ()

	;; multiple definitions without values assigned
	;; (def (x y z))
	;; TODO: remove? redundant with (declare x y z)
	((_ (var1 ...)) #'(begin (define var1 '()) ...))

	;; function definition, with fixed, variadic or only rest arguments
	;; (def (foo a b . L) (when #t (return (list a b L))))
	;; (foo 1 2 3 4)
	;; '(1 2 (3 4))
	((_ (<name> . <formals>) <body> <body>* ...)

	 ;; Kawa has no syntax parameters : return-rec and return are the parameters of the continuations , named with the
	 ;; context of the body (written by the user , not by a macro that would write the def form)
	 (with-syntax ((return-id (datum->syntax #'<body> 'return))
		       (return-rec-id (datum->syntax #'<body> 'return-rec)))

	   #'(define (<name> . <formals>)

	       (call/cc

		(lambda (return-rec-id) ; return-rec escapes from the first call

		  ;; the continuations also in the parameters : the return and return-rec written in the templates of other
		  ;; macros (see return.scm)
		  (parameterize ((current-return-rec return-rec-id))

		    (apply (letrec ((<name> (lambda <formals>

					      (call/cc

					       (lambda (return-id) ; return escapes from the current call
						 (parameterize ((current-return return-id))
						   <body> <body>* ...))))))
			     <name>)

			   (formals->list <formals>))))))))


	;; single definition without a value assigned
	;; (def x)
	((_ var) #'(define var '()))

	;; (def x 7)
	((_ var expr) #'(define var expr))

	((_ . err) #'(error "Bad def form"))

	)))








 ; end module

) ; end library
