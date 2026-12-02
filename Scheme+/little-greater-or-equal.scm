;; Translated from Scheme+ for Guile (little-greater-or-equal.scm) for Kawa.

;; Translated from Scheme+ for Racket (little-greater-or-equal.rkt) for Guile.



(define-library (Scheme+ little-greater-or-equal)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	≤
	≥)


  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define-alias ≤ <=)

  (define-alias ≥ >=)

) ; end library
