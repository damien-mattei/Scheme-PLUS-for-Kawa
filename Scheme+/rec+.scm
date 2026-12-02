;; Translated from Scheme+ for Guile (rec+.scm) for Kawa.

;; Translated from Scheme+ for Racket (rec+.rkt) for Guile.

;; DEPRECATED (Scheme+ 18.0) : rec+ is kept for the compatibility with old programs but it is no more documented
;; nor improved. Its infix parsing is done at expansion time ($nfx$-rec) and knows only the procedures of Racket ,
;; not those of the program. Use rec (SRFI 31) or a named let with the curly brackets { }.

(define-library (Scheme+ rec+)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat)
	(Scheme+ return)
	(Scheme+ nfx)
	(Scheme+ lambda-x))

  (export
	rec+)

	 

	

;; (define f (rec+ foo (lambda () (2 + 3))))
;; (f)
;; 5
	
;; list of the arguments from the formals of a procedure
;; (formals->list (a b)) -> (cons a (cons b '()))
;; (formals->list (a b . L)) -> (cons a (cons b L))
;; (formals->list L) -> L
(define-syntax formals->list

  (syntax-rules ()

    ((_ ()) '())
    ((_ (a . rest)) (cons a (formals->list rest)))
    ((_ r) r)))

;; 'return' exits from the current call (see lambda-x),
;; 'return-rec' exits from all the recursive calls to the outermost one (see def)
;; (define f (rec+ (foo n) (if (n = 0) (return-rec 'end) (foo (n - 1)))))
;; (f 5)
;; 'end
(define-syntax rec+
  ;; Kawa has no syntax parameters : syntax-case , return-rec is the parameter of the continuation , named with the
  ;; context of the body (written by the user)
  (lambda (stx)
    (syntax-case stx ()
   
      ((_ (name . formals) body0 body ...)                ; procedure
       (with-syntax ((return-rec-id (datum->syntax #'body0 'return-rec)))
	 #'(lambda formals
	     (call/cc
	      (lambda (return-rec-id)
		;; the recursive calls do not go through the outer call/cc
		(apply (letrec ((name (lambda-x formals body0 body ...)))
			 name)
		       (formals->list formals)))))))
      ((_ name expr)                                ; arbitrary object
       #'(letrec ((name ($nfx$-rec expr)))
	   name)))))

) ; end library
