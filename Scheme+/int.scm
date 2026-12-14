;; Translated from Scheme+ for Guile (int.scm) for Kawa.

;; Translated from Scheme+ for Racket (int.rkt) for Guile.

(define-library (Scheme+ int)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	integer-part)


  


;; the integer part of x , an exact integer (the procedure int of Scheme+ for Racket) : named integer-part in Kawa ,
;; because int is the type int of Java (::int , (as int x) , int[]) , that a procedure named int would hide
;; (integer-part 3.7) is 3 ; (integer-part -3.7) is -3 ; (integer-part 1e20) is 100000000000000000000
(define (integer-part x)
  (inexact->exact (truncate x)))

) ; end library
