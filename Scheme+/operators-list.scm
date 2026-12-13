;; Translated from Scheme+ for Guile (operators-list.scm) for Kawa.

;; Translated from Scheme+ for Racket (operators-list.rkt) for Guile.

;; This file is part of Scheme+

;; Copyright 2024-2025 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


;; code from Scheme+R6RS

  
(define-library (Scheme+ operators-list)

  (import
	(except (kawa base) append assoc assq assv caaaar caaadr caaar caadar caaddr caadr caar cadaar cadadr cadar caddar cadddr caddr cadr car cdaaar cdaadr cdaar cdadar cdaddr cdadr cdar cddaar cddadr cddar cdddar cddddr cdddr cddr cdr cons for-each length list list-copy list-ref make-list map member memq memv null? pair? reverse reverse! set-car! set-cdr! substring)
	(Scheme+ kawa-compat)
	(srfi 1)
	(Scheme+ syntax)
	(Scheme+ map-nested))

  (export
	definition-operator
	assignment-operator
	exponentiation-operator
	infix-operators-lst-for-parser
	right-associative-operators
	right-associative-operators-syntax
	right-associative?
	definition-operator-syntax
	assignment-operator-syntax
	exponentiation-operator-syntax
	arithmetic-operator-syntax
	infix-operators-lst-for-parser-syntax
	operators-lst
	operators-lst-syntax
	arithmetic-operator-lst-syntax
	strict-precedence-over-minus
	in/equalities-operator-syntax
	insert-in-postfix-lst
	member-in-postfix-lst
	get-postfix-lst
	reset-postfix-lst!
	insert-in-prefix-unary-lst
	member-in-prefix-unary-lst
	get-prefix-unary-lst
	reset-prefix-unary-lst!
	insert-in-executables-lst
	member-in-executables-lst
	get-executables-lst
	reset-executables-lst!
	insert-in-data-lst
	member-in-data-lst
	get-data-lst
	reset-data-lst!
	insert-in-literal-lst
	literal?
	get-literal-lst
	reset-literal-lst!
	without-literals)

	

	

	

;;  from syntax we create the quoted operators symbols with syntax->datum, but we could have done the reverse (with datum->syntax)
	
;(define orig-+ +)
	

;; Kawa : the lists of operators are read at expansion time by the macros (the square brackets , $nfx$ ...) : the
;; data of a library are not initialized at compile time , they are early constants (computed at compile time)
(define-early-constant definition-operator-syntax (list #'<+ #'+>
					 #'⥆ #'⥅
					 #':+ #'|+:|
					 ))



(define-early-constant definition-operator (map syntax->datum definition-operator-syntax))

;; ???????? a quoi ça devait servir ?
;;(define single-variable-assignment-operator-syntax (list #'<- #'->))


(define-early-constant assignment-operator-syntax ;;(append single-variable-assignment-operator-syntax
					   (list #'<- #'->
					         #'← #'→
					         #':= #'|=:| 
					         #':=> ; the walrus operator
					         #'<v #'v>
					         #'⇜ #'⇝));)
  
(define-early-constant assignment-operator (map syntax->datum assignment-operator-syntax))


(define-early-constant exponentiation-operator-syntax (list #'expt #'**))


(define-early-constant exponentiation-operator (map syntax->datum exponentiation-operator-syntax))


;; the operators that are right-associative for the Pratt parser (pratt-infix-parser.rkt) : today only
;; expt/** , aliased from exponentiation-operator-syntax so there is a single place to extend if another
;; right-associative operator is ever added.
(define-early-constant right-associative-operators-syntax exponentiation-operator-syntax)
(define-early-constant right-associative-operators exponentiation-operator)

(define (right-associative? op)
  (member-generic op right-associative-operators-syntax))




;; precedence lists


(define-early-constant calculus-operator-syntax (list (list #'* #'/ #'% #'· #'×)
				       ;;(list #'·) ; symbolic logic And
				       (list #'⊕) ; symbolic Xor
				       (list #'- #'+)
				       (list #'<< #'>>)
				       (list #'&)
				       (list #'^) ; bitwise xor
				       (list #'∣) ; it is not the keyboard character because reserved in Racket !
				       ))

(define-early-constant in/equalities-operator-syntax (list #'< #'> #'= #'≠ #'<= #'>= #'<> #'≤ #'≥ #'equal?))

(define-early-constant arithmetic-operator-syntax (append (list exponentiation-operator-syntax)
					   calculus-operator-syntax
					   (list in/equalities-operator-syntax)
					   (list (list #'and))
					   (list (list #'or))))


(define-early-constant infix-operators-lst-for-parser-syntax

  `(,(list #'∘)
    ,@arithmetic-operator-syntax
    ,(list #'~>) ; for Qi
    ,assignment-operator-syntax
    ,definition-operator-syntax))


(define-early-constant infix-operators-lst-for-parser (map-nested syntax->datum infix-operators-lst-for-parser-syntax))



;; liste à plate des operateurs

(define-early-constant arithmetic-operator-lst-syntax
  (apply append arithmetic-operator-syntax))


(define-early-constant operators-lst
  (apply append infix-operators-lst-for-parser))




(define-early-constant operators-lst-syntax
  (apply append infix-operators-lst-for-parser-syntax))

(define-early-constant strict-precedence-over-minus (take-while (lambda (x) (not (datum=? x #'-)))
						 operators-lst-syntax))


;; (define infix-operators-lst-for-parser

;;   (list

;;    (list '∘) ; composition operator (for functions) Option + k  on MacOS
    
;;    exponentiation-operator
   
;;    (list '* '/ '% '·) ;; for:a ² + 2 · a · b + b ²      AltGr + Maj + 1 --> · on french keyboard ,Option + h on MacOS

;;    ;;(list '·) ; symbolic logic And   

;;    (list '⊕) ; symbolic logic Xor
 
;;    (list '- '+) ; note + could be used as symbolic logic Or, for this reason and operator precedence i put And and Xor above
   
;;    (list '<< '>>)
   
;;    (list '&)
;;    (list '^)
;;    (list '∣)
   
;;    (list '< '> '= '≠ '<= '>= '<> 'equal?)

;;    (list 'and)
   
;;    (list 'or)
    
;;    (append assignment-operator 
;; 	   definition-operator)
     
;;    )
  
;;   )


;; Kawa : a cell (read at expansion time , modified : an early constant can not be set!)
(define-early-constant postfix-lst-cell (vector '(!)))

(define (insert-in-postfix-lst elem) ; insert it only if not already inside
  (when (not (member elem (vector-ref postfix-lst-cell 0)))
    (vector-set! postfix-lst-cell 0 (cons elem (vector-ref postfix-lst-cell 0)))))

(define (member-in-postfix-lst elem)
  (member elem (vector-ref postfix-lst-cell 0)))

(define (get-postfix-lst)
  (vector-ref postfix-lst-cell 0))

(define (reset-postfix-lst!) ; each file read starts with only the factorial as postfix operator
  (vector-set! postfix-lst-cell 0 '(!)))


;; the prefix unary operators binding as the unary minus : ~ , and those declared in the file with overload-unary-operator ,
;; require-overload-unary-operator or declare-prefix-operator (see parser-declarations.rkt) ; {a and ¬ b} is (and a (¬ b))
;; (see group-prefix-operators in infix-prefix-postfix.rkt , not has its own rule , the signs - + theirs)
;; Kawa : a cell (read at expansion time , modified : an early constant can not be set!)
(define-early-constant prefix-unary-lst-cell (vector '(~)))

(define (insert-in-prefix-unary-lst elem) ; insert it only if not already inside
  (when (not (member elem (vector-ref prefix-unary-lst-cell 0)))
    (vector-set! prefix-unary-lst-cell 0 (cons elem (vector-ref prefix-unary-lst-cell 0)))))

(define (member-in-prefix-unary-lst elem) ; elem : a symbol or a syntax object
  (define d (if (syntax? elem) (syntax->datum elem) elem))
  (and (symbol? d)
       (member d (vector-ref prefix-unary-lst-cell 0))
       #t))

(define (get-prefix-unary-lst)
  (vector-ref prefix-unary-lst-cell 0))

(define (reset-prefix-unary-lst!) ; each file read starts with only ~
  (vector-set! prefix-unary-lst-cell 0 '(~)))

;; the procedures and macros known by the infix parser, in addition to those of Racket (see known-program? in program-type.rkt) :
;; defined in the file, typed with a type of procedure, overloaded (see parser-declarations.rkt)
;; Kawa : a cell (read at expansion time , modified : an early constant can not be set!)
(define-early-constant executables-lst-cell (vector '()))

(define (insert-in-executables-lst elem) ; insert it only if not already inside
  (when (not (member elem (vector-ref executables-lst-cell 0)))
    (vector-set! executables-lst-cell 0 (cons elem (vector-ref executables-lst-cell 0)))))

(define (member-in-executables-lst elem)
  (member elem (vector-ref executables-lst-cell 0)))

(define (get-executables-lst)
  (vector-ref executables-lst-cell 0))

(define (reset-executables-lst!)
  (vector-set! executables-lst-cell 0 '()))


;; the variables typed with a type which is not a procedure, example: (type flonum? x y)
;; an expression starting with such a variable can not be a call, so (x 3 +) is postfix (see infix-prefix-postfix.rkt)
;; Kawa : a cell (read at expansion time , modified : an early constant can not be set!)
(define-early-constant data-lst-cell (vector '()))

(define (insert-in-data-lst elem) ; insert it only if not already inside
  (when (not (member elem (vector-ref data-lst-cell 0)))
    (vector-set! data-lst-cell 0 (cons elem (vector-ref data-lst-cell 0)))))

(define (member-in-data-lst elem)
  (member elem (vector-ref data-lst-cell 0)))

(define (get-data-lst)
  (vector-ref data-lst-cell 0))

(define (reset-data-lst!)
  (vector-set! data-lst-cell 0 '()))


;; the literals : symbols declared in the file with declare-literal (see parser-declarations.scm) , that the infix parser
;; must leave as they are written , because they belong to the syntax of an other macro (in Racket : the -> of _fun in
;; its FFI , (_fun _pointer -> _void)) . A literal is not an operator for the parser , even if it is one of Scheme+
;; Kawa : a cell (read at expansion time , modified : an early constant can not be set!)
(define-early-constant literal-lst-cell (vector '()))

(define (insert-in-literal-lst elem) ; insert it only if not already inside
  (when (not (member elem (vector-ref literal-lst-cell 0)))
    (vector-set! literal-lst-cell 0 (cons elem (vector-ref literal-lst-cell 0)))))

(define (literal? elem) ; elem : a symbol or a syntax object
  (define d (if (syntax? elem) (syntax->datum elem) elem))
  (and (symbol? d)
       (member d (vector-ref literal-lst-cell 0))
       #t))

(define (get-literal-lst)
  (vector-ref literal-lst-cell 0))

(define (reset-literal-lst!) ; each file read starts with no literal
  (vector-set! literal-lst-cell 0 '()))

;; the groups of operators of the parser (infix-operators-lst-for-parser) without the literals , the groups emptied are
;; removed (the order of the precedences does not change)
(define (without-literals groups)
  (if (null? (vector-ref literal-lst-cell 0))
      groups
      (filter pair?
	      (map (lambda (group)
		     (filter (lambda (op) (not (literal? op))) group))
		   groups))))


#;(define (declare-postfix-operator op) 
  (insert-in-postfix-lst op))

;; now in parser-declarations.rkt : the operator is also stored at the compilation, for the parser called by def+ , define+ ...
#;(define-syntax declare-postfix-operator
  (syntax-rules ()
    ((_ op) 
     (insert-in-postfix-lst (quote op)))))


;; replaced by verify-if-declaration-for-parser-then-store-it in parser-declarations.rkt
#;(define (verify-if-declare-postfix-operator-then-store-it-for-proc datum)  ; return a boolean
  (if (and (list? datum)
           (not (null? datum))
           (eq? (car datum) 'declare-postfix-operator))
      (begin
        (insert-in-postfix-lst (cadr datum))
        #t)
      #f))

;; replaced by verify-if-declaration-for-parser-then-store-it in parser-declarations.rkt
#;(define (verify-if-declare-postfix-operator-then-store-it datum)  ; return a boolean
  (if (and (list? datum)
           (not (null? datum))
           (eq? (car datum) 'declare-postfix-operator))
      (begin
        (insert-in-postfix-lst (cadr datum))
        (display "Parser : main.rkt : Postfix operators list :") (display (get-postfix-lst)) (newline)
        #t)
      #f))


#;(define oper-equiv-syntax (list (cons #'* #'orig-*)
				(cons #'- #'orig--)
				(cons #'+ #'orig-+)
				(cons #'/ #'orig-/)))

;(define oper-equiv-symb (map-nested-pair syntax->datum oper-equiv-syntax))

;(define oper-equiv (append oper-equiv-syntax oper-equiv-symb))

;(displayln orig-+)

#;(define oper-equiv-symbol-syntax (list (cons '* #'orig-*)
				       (cons '- #'orig--)
				       (cons '+ #'orig-+)
				       (cons '/ #'orig-/)))




 ; end module



;; > {1 & 1 ^ 0}


;; (^ (& 1 1) 0)
;; 1


;; > {1 & 1 ^ 1}


;; (^ (& 1 1) 1)
;; 0


;; > {1 & 1 ^ 1 ∣ 1}


;; (∣ (^ (& 1 1) 1) 1)
;; 1

) ; end library
