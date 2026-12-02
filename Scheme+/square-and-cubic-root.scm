;; Translated from Scheme+ for Guile (square-and-cubic-root.scm) for Kawa.

;; Translated from Scheme+ for Racket (square-and-cubic-root.rkt) for Guile.

(define-library (Scheme+ square-and-cubic-root)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	√
	∛)


  


  ;; (√ 2)
  ;; 1.4142135623730951
  ;; Kawa : (sqrt 25) is 5.0 ; √ gives the exact root of an exact square , as Racket and Guile (and R7RS : (sqrt 9) => 3)
  (define (√ x)
    (define (exact-root n) ; the exact root of the exact integer n >= 0 , or #f
      (call-with-values (lambda () (exact-integer-sqrt n))
	(lambda (s rest) (and (= rest 0) s))))
    (or (and (exact? x) (rational? x) (>= x 0)
	     (let ((n (exact-root (numerator x))) (d (exact-root (denominator x))))
	       (and n d (/ n d))))
	(sqrt x)))

  ;; (∛ 7)
  ;; 1.912931182772389
  (define ∛ (lambda (x) (expt x (/ 1 3))))

) ; end library
