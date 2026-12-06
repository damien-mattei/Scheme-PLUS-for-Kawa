;; Translated from Scheme+ for Guile (return.scm) for Kawa.

;; Translated from Scheme+ for Racket (return.rkt) for Guile.

(define-library (Scheme+ return)

  (import
	(except (kawa base) substring)
	(Scheme+ kawa-compat))

  (export
	return
	return-rec
	current-return ; the continuations of the innermost def or lambda+ being called (used by def , def-function , lambda+)
	current-return-rec)

	

	

#;(define err-string "can only be used inside def,def+,lambda+")
#;(define err-string "can only be used inside def") ; def+ and lambda-x are deprecated
(define err-string "can only be used inside def or lambda+")

;; Kawa has no syntax parameters (Racket and Guile make return and return-rec with them). def and lambda+ bind return and
;; return-rec with datum->syntax on their body : a return written in the body shadows these ones. But a return written in
;; the template of another macro used in the body is this global one : so def and lambda+ also put their continuation in
;; the parameters current-return and current-return-rec , and the global return calls it , as the syntax parameter of
;; Racket and Guile would do (the same results on the cases of def , nested def and macros). Out of def and lambda+ the
;; parameter is #f : an error , when the return is called.

;; early constants : the procedures of Scheme+ run at expansion time (parse-square-brackets ...) use def with return ,
;; and Kawa does not initialize the variables of a library at compile time
(define-early-constant current-return (make-parameter #f))
(define-early-constant current-return-rec (make-parameter #f))

(define-syntax return-rec
  (syntax-rules ()
     ((_ v ...)
      (let ((k (current-return-rec)))
	(if k
	    (k v ...)
	    (error "return-rec: can only be used inside def")))))) ; def+ and rec+ are deprecated

(define-syntax return
  (syntax-rules ()
     ((_ v ...)
      (let ((k (current-return)))
	(if k
	    (k v ...)
	    (error (string-append "return: " err-string)))))))

) ; end library
