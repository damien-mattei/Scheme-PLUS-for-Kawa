;; Translated from Scheme+ for Guile (return.scm) for Kawa.

;; Translated from Scheme+ for Racket (return.rkt) for Guile.

(define-library (Scheme+ return)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	return
	return-rec)

	

	

#;(define err-string "can only be used inside def,def+,lambda+")
#;(define err-string "can only be used inside def") ; def+ and lambda-x are deprecated
(define err-string "can only be used inside def or lambda+")

;; Kawa has no syntax parameters : return and return-rec are plain macros that give an error when they are called out of
;; def and lambda+ ; def and lambda+ bind them with datum->syntax on their body (a local return shadows these ones)
	
(define-syntax return-rec
  ;;(lambda (stx)
  (syntax-rules ()
     ((_ . _)
      #;(raise-syntax-error 'return-rec "can only be used inside def,def+,rec+")
      (raise-syntax-error 'return-rec "can only be used inside def"))) ; def+ and rec+ are deprecated
  )

(define-syntax return
  ;;(lambda (stx)
  (syntax-rules ()
     ((_ . _)
    #;(raise-syntax-error 'return "can only be used inside def,def+,lambda+")
    #;(raise-syntax-error 'return "can only be used inside def") ; def+ and lambda-x are deprecated
    (raise-syntax-error 'return "can only be used inside def or lambda+")))
  )

) ; end library
