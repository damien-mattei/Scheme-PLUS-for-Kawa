;; Translated from Scheme+ for Guile (increment.scm) for Kawa.

;; Translated from Scheme+ for Racket (increment.rkt) for Guile.



(define-library (Scheme+ increment)

  (import
	(except (kawa base) substring)
	(except (Scheme+ kawa-compat) add1))

  (export
	incf
	add1)

  
    


;; increment variable
;; this is different than add1 in DrRacket
(define-syntax incf
  (syntax-rules ()
    ((_ x)   (begin (set! x (+ x 1))
		    x))))

(define-syntax add1
  (syntax-rules ()
    ((_ x)   (+ x 1))))




 ; end library

) ; end library
