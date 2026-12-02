;; match.scm

;; Kawa Scheme version

;; The pattern matcher of Scheme+ for Kawa : the portable hygienic matcher of Alex Shinn , written in syntax-rules and
;; placed in the Public Domain (match.upstream.scm , the same one as (ice-9 match) of Guile , used by Scheme+ for
;; Guile). The match of Kawa has another syntax.
;; The records are not matched by Scheme+ : the record helpers of the matcher give an error.

(define-library (Scheme+ match)

  (export match match-lambda match-lambda* match-let match-let* match-letrec)

  (import (except (kawa base) match slot-ref slot-set!))

  (define-syntax slot-ref (syntax-rules () ((_ rtd rec n) (error "match : the records are not supported"))))
  (define-syntax slot-set! (syntax-rules () ((_ rtd rec n value) (error "match : the records are not supported"))))
  (define-syntax is-a? (syntax-rules () ((_ rec rtd) #f)))

  (include "match.upstream.scm")

  ) ; end library
