;; Translated from Scheme+ for Guile (int.scm) for Kawa.

;; Translated from Scheme+ for Racket (int.rkt) for Guile.

(define-library (Scheme+ int)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	int)


  


;; (int -3.7)
;; -3
(define (int x)
  (inexact->exact (truncate x)))

) ; end library
