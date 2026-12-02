;; Translated from Scheme+ for Guile (factorial.scm) for Kawa.

;; Translated from Scheme+ for Racket (factorial.rkt) for Guile.

(define-library (Scheme+ factorial)

  (import
	(except (kawa base) ! substring)
	(Scheme+ kawa-compat))

  (export
	!)

  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

) ; end library
