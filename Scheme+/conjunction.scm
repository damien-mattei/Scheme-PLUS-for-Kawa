;; Translated from Scheme+ for Guile (conjunction.scm) for Kawa.

;; Translated from Scheme+ for Racket (conjunction.rkt) for Guile.

(define-library (Scheme+ conjunction)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	&&)

	

	(define (&& f . r)
	     
	   (cond ((null? r) f)
		 (f (apply && r))
		 (else #f)))
	



 ;  end library

) ; end library
