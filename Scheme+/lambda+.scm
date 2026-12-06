;; Translated from Scheme+ for Guile (lambda+.scm) for Kawa.

;; Translated from Scheme+ for Racket (lambda+.rkt) for Guile.

;; lambda+ : a lambda with return. The infix is written as everywhere between { } and converted by the reader at the
;; reading (lambda-x , the lambda+ of before , converts also its body at the expansion with $nfx$-rec).

(define-library (Scheme+ lambda+)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat)
	(Scheme+ return))

  (export
	lambda+)

	

	


	;; (define foo (lambda+ () 7))
	;; (foo)
	;; 7

	;; > (define foo (lambda+ () (return {3 * 5 + 2})
	;;                        'not_good))
	;; > (foo)
	;; 17

	;; the symbol sym is written in the datum d (the body of a lambda+) : the call/cc of return is made only when
	;; return is used (a return produced by another macro of the body is not seen)
	(define (uses-symbol? sym d)
	    (cond ((eq? d sym) #t)
		  ((pair? d) (or (uses-symbol? sym (car d))
				 (uses-symbol? sym (cdr d))))
		  ((vector? d) (uses-symbol? sym (vector->list d)))
		  (else #f)))

	(define-syntax lambda+
	  (lambda (stx)
  	    (syntax-case stx ()
	      ;; without return in its body : a lambda , no call/cc
	      ((_ <formals> <body> <body>* ...)
	       (not (uses-symbol? 'return (syntax->datum #'(<body> <body>* ...))))
	       #'(lambda <formals> <body> <body>* ...))

	      ;; formals can be a list of arguments, a list with a rest argument or only a rest argument
	      ;; (lambda+ (a b . L) ...)  (lambda+ L ...)  (lambda+ () ...)
	      ((_ <formals> <body> <body>* ...)

	       ;; Kawa has no syntax parameters : return is the parameter of the continuation , named with the context of the
	       ;; body (written by the user)
	       (with-syntax ((return-id (datum->syntax #'<body> 'return)))
		 #'(lambda <formals>
		     (call/cc
		      (lambda (return-id)
			;; the continuation also in the parameter : the return written in the template of another macro
			;; (see return.scm)
			(parameterize ((current-return return-id))
			  <body>
			  <body>*
			  ...)))))))))

	


 ; end module

) ; end library
