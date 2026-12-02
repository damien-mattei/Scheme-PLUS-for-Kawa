;; Translated from Scheme+ for Guile (recursive-apply.scm) for Kawa.

;; Translated from Scheme+ for Racket (recursive-apply.rkt) for Guile.

(define-library (Scheme+ recursive-apply)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	recursive-apply)


	

	;;(require Scheme+/atom)


	(define (recursive-apply L)

	  (cond ((not (list? L)) L) ;;((atom? L) L)
		;; now should be a list
		((null? L) L)
		((procedure? (car L)) ; something to evaluate
		 (apply (car L)
			(map recursive-apply (cdr L))))
		(else L))) ; a simple list of data
	



 ;  end library

) ; end library
