;; kawa-types.scm

;; Kawa Scheme version

;; The final pass of the type annotation in Kawa. The annotation (annot+.scm , the same as in Racket) writes the
;; operations of racket/flonum and racket/fixnum : (fl+ x y) when x and y are flonums , (fx+ i 1) when i is a fixnum ,
;; ($bracket-apply-vector-natural$ v i) when v is a vector. Kawa has no such operations : this pass
;;  1. declares to Kawa the types that these operations show : each variable is resolved to its binding (lexical scope)
;;     and its binding gets ::double (flonum? , ℝ , ℝ⁺) , ::long (fixnum? , ℕ , ℤ , ℕ* , ℤ*) or ::vector ; a variable
;;     with two different types (or an exact integer literal and a flonum) gets no declaration , nor a variable of
;;     numbers that receives a value whose type is not known (the result of a call , of an operation of a flonum and a
;;     fixnum ...) : a declaration would convert it silently ({err <+ 0} then {err <- err + x ²} : err must not be
;;     ::long) ; a vector may receive any value (a wrong one is an error of conversion , not silent) ; a procedure whose
;;     result is such an operation gets the type of its result. With the declarations Kawa compiles the arithmetic into
;;     the primitive operations of the JVM (2 to 17 times faster on the benchmarks , kawa-port/rapport-point-8-1.md).
;;  2. writes ::int for a variable that the program asks for : (type int i) in a top-level procedure declares the
;;     variables named i of that procedure ::int (32 bits : the loops of HotSpot are much faster , but an int overflows
;;     silently : only on request , never by default) ;
;;  3. casts to double or long the arguments of a typed operation that are neither a literal , nor a variable declared
;;     of that type , nor the result of a typed operation (a vector-ref , a call ...) : (fl* v[i] w[j]) ->
;;     (orig-* (as double (vector-ref v i)) (as double (vector-ref w j))) , the primitive operation of the JVM ;
;;  4. writes the operations : fl+ fx+ ... -> orig-+ (the + of Kawa , even when the program overloads +) ... ; flexp
;;     flsqrt ... -> java.lang.Math:exp ... ; fx->fl -> (as double ...) ; (fx≠ a b) and (fl≠ a b) -> (not (orig-= a b)).
;; The source of the program is not changed elsewhere : the same code as Racket before this pass.

;; Copyright 2026 Damien MATTEI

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


(define-library (SRFI-105 kawa-types)

  (import (kawa base)
	  (only (srfi 1) filter)
	  (only (srfi 69) make-hash-table hash-table-ref/default hash-table-set!))

  (export kawa-int-requests
	  kawa-final-pass)

  (begin

    ;; ---------- the operations written by the annotation

    ;; the operations whose arguments are all flonums (double) , and whose result is a flonum
    (define flonum-ops
      '(fl+ fl- fl* fl/ flabs flsqrt flexp fllog flsin flcos fltan flatan flexpt flmin flmax flfloor flceiling flround
	    fltruncate))
    ;; the comparisons of flonums : arguments flonums , result boolean
    (define flonum-comparisons '(fl< fl> fl<= fl>= fl= fl≠))
    ;; the operations whose arguments are all fixnums (long) , and whose result is a fixnum
    (define fixnum-ops '(fx+ fx- fx* fxquotient fxremainder fxmodulo fxabs fxmin fxmax fxnot))
    (define fixnum-comparisons '(fx< fx> fx<= fx>= fx= fx≠))
    ;; a flonum and a fixnum (fl+/fx : the fixnum second , fx/fl+ : first) , result a flonum or a boolean
    (define flonum-fixnum-ops '(fl+/fx fl-/fx fl*/fx fl//fx flmin/fx))
    (define fixnum-flonum-ops '(fx/fl+ fx/fl- fx/fl* fx/fl/ fx/flmin))
    (define flonum-fixnum-comparisons '(fl</fx fl>/fx fl<=/fx fl>=/fx fl=/fx fl≠/fx))
    (define fixnum-flonum-comparisons '(fx/fl< fx/fl> fx/fl<= fx/fl>= fx/fl= fx/fl≠))
    ;; a fixnum to a flonum
    (define fixnum->flonum-ops '(fx->fl ->fl))
    ;; the accesses to a vector by an index (a fixnum)
    (define vector-accesses '($bracket-apply-vector-natural$ $bracket-apply-vector-integer$))

    ;; the names written in Kawa
    ;; (the names of java.lang.Math are written as strings : the reader of Kawa reads a:b as an access to a member ;
    ;; they are made symbols below , written by the converter as they are , read by Kawa as java.lang.Math:exp)
    (define kawa-names-text
      '((fl+ . orig-+) (fl- . orig--) (fl* . orig-*) (fl/ . orig-/)
	(fl< . orig-<) (fl> . orig->) (fl<= . orig-<=) (fl>= . orig->=) (fl= . orig-=) (fl≠ . orig-≠)
	(fx+ . orig-+) (fx- . orig--) (fx* . orig-*)
	(fx< . orig-<) (fx> . orig->) (fx<= . orig-<=) (fx>= . orig->=) (fx= . orig-=) (fx≠ . orig-≠)
	(flabs . "java.lang.Math:abs") (fxabs . abs) (flsqrt . "java.lang.Math:sqrt") (flexp . "java.lang.Math:exp")
	(fllog . "java.lang.Math:log") (flsin . "java.lang.Math:sin") (flcos . "java.lang.Math:cos")
	(fltan . "java.lang.Math:tan") (flatan . "java.lang.Math:atan") (flexpt . "java.lang.Math:pow")
	(flfloor . "java.lang.Math:floor") (flceiling . "java.lang.Math:ceil") (flround . "java.lang.Math:rint")
	(fltruncate . truncate) (flmin . min) (flmax . max) (fxmin . min) (fxmax . max)
	(fxquotient . quotient) (fxremainder . remainder) (fxmodulo . modulo) (fxnot . bitwise-not)
	;; the operations of a flonum and a fixnum (fl+/fx , fx/fl< ...) are kept : macros of Scheme+ (flonum-fixnum.scm)
	;; with a guard at run time , the result of the generic operation ((* x 0) is the exact 0)
	))

    (define kawa-names
      (map (lambda (p) (if (string? (cdr p)) (cons (car p) (string->symbol (cdr p))) p)) kawa-names-text))

    ;; the declarations of Kawa (the reader of Kawa reads ::double as a type , not a symbol)
    (define double-declaration (string->symbol "::<double>"))
    (define long-declaration (string->symbol "::<long>"))
    (define int-declaration (string->symbol "::<int>"))
    (define vector-declaration (string->symbol "::<vector>"))
    ;; the boxes : double->flonum and long->integer of Scheme+ (kawa-compat.scm) , procedures returning Object (not
    ;; (as real d) nor (gnu.math.DFloNum:make d) : Kawa makes them java.lang.Double again)
    (define dflonum-make 'double->flonum)
    (define intnum-make 'long->integer)

    ;; the operations of R7RS whose first argument is a vector
    (define vector-procedures '(vector-ref vector-set! vector-length vector-fill!))

    ;; the type of the result of an expression , from its operation : double , long , or #f (unknown) ; the literals :
    ;; double-literal (an inexact real) , long-literal (an exact integer)
    (define (result-kind e)
      (cond ((and (pair? e) (symbol? (car e)))
	     (let ((h (car e)))
	       (cond ((or (memq h flonum-ops) (memq h fixnum->flonum-ops)) ; (not fl+/fx ... : their result can be exact)
		      'double)
		     ((memq h fixnum-ops) 'long)
		     (else #f))))
	    ((and (real? e) (inexact? e)) 'double-literal)
	    ((and (integer? e) (exact? e)) 'long-literal)
	    (else #f)))


    ;; ---------- the bindings : a name , what the code shows of its type

    (define-record-type binding
      (make-binding name doubles longs vectors double-literals long-literals int? fixed? sources unknowns)
      binding?
      (name binding-name)
      (doubles binding-doubles set-binding-doubles!)
      (longs binding-longs set-binding-longs!)
      (vectors binding-vectors set-binding-vectors!)
      (double-literals binding-double-literals set-binding-double-literals!)
      (long-literals binding-long-literals set-binding-long-literals!)
      (int? binding-int? set-binding-int?!)
      (fixed? binding-fixed?) ; a binding that is never declared (a field of a class)
      (sources binding-sources set-binding-sources!) ; the bindings whose values it receives ({x <- y})
      (unknowns binding-unknowns set-binding-unknowns!)) ; the number of values it receives whose type is not known

    (define (new-binding name ints)
      (make-binding name 0 0 0 0 0 (and (memq name ints) #t) #f '() 0))

    ;; a field of a class : a binding of its name (it hides the variables of the same name) , never declared
    (define (field-binding name)
      (make-binding name 0 0 0 0 0 #f #t '() 0))

    ;; the fields and the methods of a class of Kawa : (define-simple-class name (super ...) spec ...) , a field
    ;; (name option ...) , a method ((name . formals) body ...)
    (define (class-form? x)
      (and (list? x) (pair? x) (memq (car x) '(define-simple-class define-class)) (>= (length x) 3)))
    (define (class-fields x)
      (let loop ((specs (cdddr x)) (acc '()))
	(cond ((null? specs) (reverse acc))
	      ((and (pair? (car specs)) (symbol? (caar specs))) (loop (cdr specs) (cons (caar specs) acc)))
	      (else (loop (cdr specs) acc)))))
    (define (method-spec? spec) (and (pair? spec) (pair? (car spec)) (symbol? (caar spec))))

    ;; the type declared for a binding : ::int ::long ::double ::vector or #f
    (define (binding-type b)
      (binding-type-visiting b '()))

    ;; visiting : the bindings whose type is being computed (a cycle {x <- y} {y <- x} is not a contradiction)
    (define (binding-type-visiting b visiting)
      (let* ((d (binding-doubles b)) (l (binding-longs b)) (v (binding-vectors b))
	     (dl (binding-double-literals b)) (ll (binding-long-literals b))
	     (candidate
	      (cond ((binding-fixed? b) #f)
		    ((binding-int? b) (and (= d 0) (= v 0) (= dl 0) int-declaration)) ; asked by the program
		    ((and (> d 0) (= l 0) (= v 0) (= ll 0)) double-declaration)
		    ((and (> l 0) (= d 0) (= v 0) (= dl 0)) long-declaration)
		    ((and (> v 0) (= d 0) (= l 0) (= dl 0) (= ll 0)) vector-declaration)
		    (else #f))))
	(define (compatible? t) ; the type of a source , for the candidate
	  (or (eq? t candidate)
	      (and (memq candidate (list long-declaration int-declaration))
		   (memq t (list long-declaration int-declaration)) #t)))
	(cond ((not candidate) #f)
	      ((or (eq? candidate vector-declaration) (binding-int? b)) candidate) ; a vector , or asked by the program
	      ((> (binding-unknowns b) 0) #f) ; a value of a type not known : no declaration of numbers
	      ((let every ((ss (binding-sources b)))
		 (or (null? ss)
		     (and (or (memq (car ss) visiting)
			      (compatible? (binding-type-visiting (car ss) (cons b visiting))))
			  (every (cdr ss)))))
	       candidate)
	      (else #f))))

    (define (note! b kind)
      (when (binding? b) ; (the name of a named let is not a binding of a value)
	(case kind
	  ((double) (set-binding-doubles! b (+ 1 (binding-doubles b))))
	  ((long) (set-binding-longs! b (+ 1 (binding-longs b))))
	  ((vector) (set-binding-vectors! b (+ 1 (binding-vectors b))))
	  ((double-literal) (set-binding-double-literals! b (+ 1 (binding-double-literals b))))
	  ((long-literal) (set-binding-long-literals! b (+ 1 (binding-long-literals b))))
	  (else #f))))

    ;; the binding of a name in the environment (an association list name -> binding) , or #f
;; (do ((x init step) ...) (test result ...) body ...) of R7RS (not the do of Scheme+ : (do body ... while test))
    (define (r7rs-do? x)
      (and (pair? x) (eq? (car x) 'do) (pair? (cdr x)) (list? (cadr x)) (pair? (cddr x)) (list? (caddr x))
	   (pair? (caddr x))
	   (let every ((vs (cadr x)))
	     (or (null? vs)
		 (and (pair? (car vs)) (symbol? (caar vs)) (list? (car vs)) (<= 2 (length (car vs)) 3)
		      (every (cdr vs)))))))

;; the assignments of Scheme+ : the targets first ((<- x y expr) , set! := :=> ...) or last ((-> expr x y) ...)
    (define assignments-targets-first '(set! := <- ← :=> <v ⇜))
    (define assignments-targets-last '(-> → =: v> ⇝))
    ;; (op target ... expr) or (op expr target ...) -> (targets . expr) , or #f
    (define (assignment-parts x)
      (cond ((not (and (list? x) (pair? x) (>= (length x) 3))) #f)
	    ((memq (car x) assignments-targets-first)
	     (let ((r (reverse (cdr x)))) (cons (reverse (cdr r)) (car r))))
	    ((memq (car x) assignments-targets-last)
	     (cons (cddr x) (cadr x)))
	    (else #f)))
    ;; an access by square brackets , as a target
    (define (bracket-target? t)
      (and (pair? t) (symbol? (car t))
	   (memq (car t) '(bracket-apply $bracket-apply-vector-natural$ $bracket-apply-vector-integer$
					 $bracket-apply-string-natural$ $bracket-apply-string-integer$ $bracket-apply-vector$
					 $bracket-apply-string$ $bracket-apply-hash-table$ $bracket-apply-overloaded$))))

    (define (lookup name env)
      (let ((p (assq name env)))
	(and p (cdr p))))

    ;; a value given to a binding (initial value , step of a do , assignment , argument of a named let)
    (define (note-value! b e env)
      (when (binding? b)
	(let ((k (result-kind e)))
	  (cond (k (note! b k))
		((and (list? e) (= (length e) 4) (eq? (car e) 'if)) ; (if test a b) : the value is a or b
		 (note-value! b (caddr e) env)
		 (note-value! b (cadddr e) env))
		((and (symbol? e) (binding? (lookup e env))) ; the value of another variable : its type at the end
		 (set-binding-sources! b (cons (lookup e env) (binding-sources b))))
		(else (set-binding-unknowns! b (+ 1 (binding-unknowns b))))))))


    ;; ---------- the requests of ::int : (type int i ...) in a top-level procedure

    ;; the names asked ::int by (type int name ...) in each top-level definition of the forms read (before the
    ;; annotation) : an association list (procedure-name . names) ; #f for the top level
    (define (kawa-int-requests forms)
      (define (ints-in x)
	(cond ((and (pair? x) (eq? (car x) 'type) (pair? (cdr x)) (eq? (cadr x) 'int) (list? (cddr x)))
	       (filter symbol? (cddr x)))
	      ((pair? x) (append (ints-in (car x)) (ints-in (cdr x))))
	      (else '())))
      (define (defined-name f)
	(and (pair? f) (memq (car f) '(define def)) (pair? (cdr f))
	     (cond ((symbol? (cadr f)) (cadr f))
		   ((and (pair? (cadr f)) (symbol? (car (cadr f)))) (car (cadr f)))
		   (else #f))))
      (let loop ((fs forms) (acc '()))
	(cond ((null? fs) acc)
	      ((not (pair? fs)) acc)
	      (else
	       (let* ((f (car fs))
		      (sub (cond ((and (pair? f) (memq (car f) '(define-library begin module))) (loop (cdr f) '()))
				 (else '())))
		      (name (defined-name f))
		      (ints (if (and name (not (and (pair? f) (memq (car f) '(define-library begin module)))))
				(ints-in f)
				'())))
		 (loop (cdr fs) (append sub (if (null? ints) acc (cons (cons name ints) acc)))))))))


    ;; ---------- the walk : the bindings of the code and what the operations show of their types

    ;; sites : eq table , a binding form (the formals of a lambda , a binding (x init) of a let , a variable of a do ,
    ;; a (define x e)) -> its binding(s) ; results : the definition of a procedure -> the kind of its result
    (define (kawa-final-pass forms int-requests)
      (define sites (make-hash-table eq?))
      (define results (make-hash-table eq?))
      ;; a typed operation -> the list of (kind . binding) of its arguments : the kind (double long) and the binding of
      ;; an argument that is a variable (#f otherwise)
      (define typed-apps (make-hash-table eq?))

      (define (simple-formals f) ; the symbols of a list of parameters , #f when it is not a simple list
	(cond ((null? f) '())
	      ((and (pair? f) (symbol? (car f)) (not (memq (car f) '(#!optional #!rest #!key))))
	       (let ((r (simple-formals (cdr f)))) (and r (cons (car f) r))))
	      (else #f)))

      (define (bind-formals! formals env ints)
	;; the parameters of a lambda : (x y) ; with a rest (x . r) or #!optional : not declared
	(let ((names (simple-formals formals)))
	  (if names
	      (let ((bs (map (lambda (n) (new-binding n ints)) names)))
		(hash-table-set! sites formals bs)
		(append (map cons names bs) env))
	      env)))

      ;; the names defined in a body (define , <+) : bound at the beginning of the body (as letrec*)
      (define (bind-body! body env ints)
	(let loop ((b body) (env env))
	  (if (not (pair? b))
	      env
	      (let ((f (car b)))
		(cond ((and (pair? f) (memq (car f) '(define <+)) (pair? (cdr f)) (symbol? (cadr f))
			    (pair? (cddr f)) (null? (cdddr f)))
		       (let ((bd (new-binding (cadr f) ints)))
			 (hash-table-set! sites f (list bd))
			 (loop (cdr b) (cons (cons (cadr f) bd) env))))
		      ((and (pair? f) (eq? (car f) 'define) (pair? (cdr f)) (pair? (cadr f)) (symbol? (car (cadr f))))
		       (loop (cdr b) (cons (cons (car (cadr f)) (list 'proc f)) env))) ; a procedure : its definition
		      (else (loop (cdr b) env)))))))

      (define (walk-body body env ints)
	(let ((env (bind-body! body env ints)))
	  (for-each (lambda (f) (walk f env ints)) (if (list? body) body '()))
	  env))

      (define (walk x env ints)
	(when (pair? x)
	  (let ((h (car x)))
	    (cond
	     ((memq h '(quote quasiquote syntax quasisyntax)) #f)
	     ;; (lambda formals body ...)
	     ((and (memq h '(lambda λ)) (pair? (cdr x)))
	      (walk-body (cddr x) (bind-formals! (cadr x) env ints) ints))
	     ;; (define (name . formals) body ...) : the result of the procedure
	     ((and (eq? h 'define) (pair? (cdr x)) (pair? (cadr x)) (symbol? (car (cadr x))))
	      (let* ((formals (cdr (cadr x)))
		     (env2 (bind-formals! formals env ints))
		     (body (cddr x)))
		(walk-body body env2 ints)
		(when (and (list? body) (pair? body))
		  (let ((last-e (car (reverse body))))
		    (hash-table-set! results x (or (result-kind last-e)
						   (and (symbol? last-e) (lookup last-e env2))))))))
	     ;; (define x e) , (<+ x e) : the binding made by bind-body! (or a new one at the top level)
	     ((and (memq h '(define <+)) (pair? (cdr x)) (symbol? (cadr x)) (pair? (cddr x)))
	      (let ((b (or (lookup (cadr x) env) #f)))
		(when (and b (pair? (cddr x))) (note-value! b (caddr x) env))
		(walk (caddr x) env ints)))
	     ;; assignments : each variable target receives the value ; a list of targets (a b) receives the values of
	     ;; (values e1 e2) in order , or values of a type not known
	     ((assignment-parts x)
	      => (lambda (parts)
		   (let ((targets (car parts)) (e (cdr parts)))
		     (for-each (lambda (tg)
				 (cond ((symbol? tg) (note-value! (lookup tg env) e env))
				       ;; an access : as an expression (v[i] : v is a vector , i an integer)
				       ((bracket-target? tg) (walk tg env ints))
				       ((list? tg)
					(let ((vals (and (pair? e) (eq? (car e) 'values) (list? e) (= (length (cdr e)) (length tg))
							 (cdr e))))
					  (let loop ((ns tg) (vs vals))
					    (when (pair? ns)
					      (when (symbol? (car ns))
						(if vs
						    (note-value! (lookup (car ns) env) (car vs) env)
						    (let ((b (lookup (car ns) env)))
						      (when (binding? b) (set-binding-unknowns! b (+ 1 (binding-unknowns b)))))))
					      (loop (cdr ns) (and vs (cdr vs)))))))))
			       targets)
		     (walk e env ints))))
	     ;; (let name ((x init) ...) body ...) : a loop , its calls give values to the variables
	     ((and (eq? h 'let) (pair? (cdr x)) (symbol? (cadr x)) (pair? (cddr x)) (list? (caddr x)))
	      (let* ((bindings (caddr x))
		     (bs (map (lambda (bd) (and (pair? bd) (symbol? (car bd)) (new-binding (car bd) ints))) bindings)))
		(for-each (lambda (bd b) (when b
					   (hash-table-set! sites bd (list b))
					   (when (pair? (cdr bd)) (note-value! b (cadr bd) env) (walk (cadr bd) env ints))))
			  bindings bs)
		(let ((env2 (append (filter (lambda (p) (cdr p))
					    (map (lambda (bd b) (cons (and b (binding-name b)) b)) bindings bs))
				    (cons (cons (cadr x) (cons 'loop bs)) env))))
		  (walk-body (cdddr x) env2 ints))))
	     ;; (let ((x init) ...) body ...) , let* letrec letrec*
	     ((and (memq h '(let let* letrec letrec*)) (pair? (cdr x)) (list? (cadr x)))
	      (let loop ((bds (cadr x)) (env2 env))
		(if (null? bds)
		    (walk-body (cddr x) env2 ints)
		    (let ((bd (car bds)))
		      (if (and (pair? bd) (symbol? (car bd)))
			  (let ((b (new-binding (car bd) ints)))
			    (hash-table-set! sites bd (list b))
			    (when (pair? (cdr bd))
			      (note-value! b (cadr bd) env2)
			      (walk (cadr bd) (if (eq? h 'let) env env2) ints))
			    (loop (cdr bds) (cons (cons (car bd) b) env2)))
			  (loop (cdr bds) env2))))))
	     ;; (do ((x init step) ...) (test result ...) body ...)
	     ((r7rs-do? x)
	      (let* ((vars (cadr x))
		     (bs (map (lambda (v) (and (pair? v) (symbol? (car v)) (new-binding (car v) ints))) vars)))
		(for-each (lambda (v b) (when b
					  (hash-table-set! sites v (list b))
					  (when (pair? (cdr v)) (note-value! b (cadr v) env) (walk (cadr v) env ints))))
			  vars bs)
		(let ((env2 (append (filter (lambda (p) (car p))
					    (map (lambda (v b) (cons (and b (binding-name b)) b)) vars bs))
				    env)))
		  (for-each (lambda (v b) (when (and b (pair? (cdr v)) (pair? (cddr v)))
					    (note-value! b (caddr v) env2) (walk (caddr v) env2 ints)))
			    vars bs)
		  (for-each (lambda (e) (walk e env2 ints)) (if (list? (caddr x)) (caddr x) '()))
		  (walk-body (cdddr x) env2 ints))))
	     ;; a class of Kawa : the fields bound in the methods (never declared) , the parameters of the methods declared
	     ((class-form? x)
	      (let ((env2 (append (map (lambda (n) (cons n (field-binding n))) (class-fields x)) env)))
		(for-each (lambda (spec)
			    (when (method-spec? spec)
			      (walk-body (cdr spec) (bind-formals! (cdar spec) env2 ints) ints)))
			  (cdddr x))))
	     ;; (for (init test step) body ...) of Scheme+ : the variable of init ({i <+ 0}) is bound in test , step , body
	     ((and (eq? h 'for) (pair? (cdr x)) (list? (cadr x)) (= (length (cadr x)) 3))
	      (let* ((clause (cadr x))
		     (env2 (bind-body! (list (car clause)) env ints)))
		(for-each (lambda (e) (walk e env2 ints)) clause)
		(walk-body (cddr x) env2 ints)))
	     ;; the typed operations : the types of their arguments
	     ((symbol? h)
	      (let ((args (if (list? (cdr x)) (cdr x) '()))
		    (kind-of-args
		     (cond ((or (memq h flonum-ops) (memq h flonum-comparisons)) (lambda (i) 'double))
			   ((or (memq h fixnum-ops) (memq h fixnum-comparisons) (memq h fixnum->flonum-ops))
			    (lambda (i) 'long))
			   ((or (memq h flonum-fixnum-ops) (memq h flonum-fixnum-comparisons))
			    (lambda (i) (if (= i 0) 'double 'long)))
			   ((or (memq h fixnum-flonum-ops) (memq h fixnum-flonum-comparisons))
			    (lambda (i) (if (= i 0) 'long 'double)))
			   ((memq h vector-accesses) (lambda (i) (if (= i 0) 'vector 'long)))
			   ((memq h vector-procedures) (lambda (i) (and (= i 0) 'vector)))
			   (else #f)))
		    (loop-binding (lookup h env)))
		(when kind-of-args
		  (let loop ((as args) (i 0) (acc '()))
		    (if (pair? as)
			(let ((b (and (symbol? (car as)) (lookup (car as) env))))
			  (when (symbol? (car as)) (note! b (kind-of-args i)))
			  (loop (cdr as) (+ i 1) (cons (cons (kind-of-args i) b) acc)))
			;; the typed operations whose arguments may be primitives (not the accesses to vectors , not the
			;; operations of a flonum and a fixnum : macros of Scheme+ , their arguments are values of Scheme)
			(unless (or (memq h vector-accesses) (memq h vector-procedures)
				    (memq h flonum-fixnum-ops) (memq h fixnum-flonum-ops)
				    (memq h flonum-fixnum-comparisons) (memq h fixnum-flonum-comparisons))
			  (hash-table-set! typed-apps x (reverse acc))))))
		;; a call of a named let : the values of its variables
		(when (and (pair? loop-binding) (eq? (car loop-binding) 'loop))
		  (let loop ((as args) (bs (cdr loop-binding)))
		    (when (and (pair? as) (pair? bs))
		      (when (car bs) (note-value! (car bs) (car as) env))
		      (loop (cdr as) (cdr bs)))))
		;; the arguments as a body : the definitions in the body of a macro (while , for , when ...) are bound there
		(walk-body args env ints)))
	     (else (for-each (lambda (a) (walk a env ints)) (if (list? x) x '())))))))

;; ---------- the rewriting : the declarations at the binding sites , the names of Kawa , the casts and the boxes
      ;;
      ;; A double of Kawa (::double) is a primitive double of Java : out of the typed code Kawa puts it in a
      ;; java.lang.Double , that is not equal? nor eqv? to the flonums of Kawa (gnu.math.DFloNum : (equal? 5.0 x) is #f).
      ;; So a typed expression of flonums , in a place where a value of Scheme is needed (an argument of a procedure ,
      ;; an element of a list , the result of a procedure not typed ...) , is boxed by (double->flonum e) : a flonum of
      ;; Kawa ((as real e) or (gnu.math.DFloNum:make e) are not enough : Kawa makes them java.lang.Double again).
      ;; The contexts : obj (a value of Scheme is needed) , prim (a primitive is welcome : an argument of a typed
      ;; operation , the value of a typed variable , the result of a typed procedure , a value not used).
      ;; The integers typed ::long or ::int are boxed too , by (long->integer e) : a java.lang.Long is equal? to
      ;; the integers of Kawa , but not always an exact integer for its procedures ((sqrt l) is NaN for a Long -2).

      (define (declared-formals formals)
	(let ((bs (hash-table-ref/default sites formals #f)))
	  (if (not bs)
	      formals
	      (let loop ((f formals) (bs bs))
		(if (null? f)
		    '()
		    (let ((t (binding-type (car bs))))
		      (if t
			  (cons (car f) (cons t (loop (cdr f) (cdr bs))))
			  (cons (car f) (loop (cdr f) (cdr bs))))))))))

      (define (site-type site)
	(let ((bs (hash-table-ref/default sites site #f)))
	  (and bs (car bs) (binding-type (car bs)))))

      (define (result-type def)
	(let ((r (hash-table-ref/default results def #f)))
	  (cond ((eq? r 'double) double-declaration)
		((eq? r 'long) long-declaration)
		((binding? r) (let ((t (binding-type r))) (and (memq t (list double-declaration long-declaration int-declaration)) t)))
		(else #f))))

      (define (rename x)
	(cond ((symbol? x) (let ((p (assq x kawa-names))) (if p (cdr p) x)))
	      (else x)))

      ;; the environments of the rewriting , made again from the sites of the walk
      (define (formals-env formals env)
	(let ((bs (hash-table-ref/default sites formals #f)) (names (simple-formals formals)))
	  (if (and bs names) (append (map cons names bs) env) env)))
      (define (body-env body env)
	(let loop ((b body) (env env))
	  (if (not (pair? b))
	      env
	      (let ((f (car b)))
		(cond ((and (pair? f) (memq (car f) '(define <+)) (pair? (cdr f)) (symbol? (cadr f))
			    (hash-table-ref/default sites f #f))
		       => (lambda (bs) (loop (cdr b) (cons (cons (cadr f) (car bs)) env))))
		      ((and (pair? f) (eq? (car f) 'define) (pair? (cdr f)) (pair? (cadr f)) (symbol? (car (cadr f))))
		       (loop (cdr b) (cons (cons (car (cadr f)) (list 'proc f)) env)))
		      (else (loop (cdr b) env)))))))

      (define (typed-procedure-result x env) ; the declared result of the procedure called by x , or #f
	(and (pair? x) (symbol? (car x))
	     (let ((p (lookup (car x) env)))
	       (and (pair? p) (eq? (car p) 'proc) (result-type (cadr p))))))

      ;; the primitive type of a typed expression : double , long (::long or ::int) , or #f
      (define (primitive-kind x env)
	(define (of-declaration t) (cond ((eq? t double-declaration) 'double)
					 ((or (eq? t long-declaration) (eq? t int-declaration)) 'long)
					 (else #f)))
	(cond ((symbol? x) (let ((b (lookup x env))) (and (binding? b) (of-declaration (binding-type b)))))
	      ((pair? x) (let ((k (result-kind x)))
			   (if (memq k '(double long)) k (of-declaration (typed-procedure-result x env)))))
	      (else #f)))

      (define (box ctx x env rx)
	(if (eq? ctx 'obj)
	    (case (primitive-kind x env)
	      ((double) (list dflonum-make rx))
	      ((long) (list intnum-make rx))
	      (else rx))
	    rx))

      (define (context-of-type t) ; the context of the value of a binding of type t
	(if (memq t (list double-declaration long-declaration int-declaration)) 'prim 'obj))

      ;; an argument of a typed operation : cast to double or long when Kawa can not know its type
      (define (typed-argument a kind b env)
	(let ((ra (rewrite a env 'prim))
	      (declared (cond ((eq? kind 'double) double-declaration)
			      ((eq? kind 'long) long-declaration)
			      (else #f))))
	  (cond ((not declared) ra)
		((number? a) ra) ; a literal
		((and (binding? b) (let ((t (binding-type b)))
				     (or (eq? t declared) (and (eq? kind 'long) (eq? t int-declaration)))))
		 ra) ; a variable declared of that type
		((and (pair? a) (eq? (result-kind a) kind)) ra) ; the result of a typed operation of that type
		((and (pair? a) (eq? (typed-procedure-result a env) declared)) ra) ; a procedure typed of that type
		(else (list 'as (if (eq? kind 'double) 'double 'long) ra)))))

      ;; a body : the last form in the context ctx , the others not used
      (define (rewrite-body body env ctx)
	(let ((env (body-env body env)))
	  (let loop ((b body))
	    (cond ((null? b) '())
		  ((not (pair? b)) b)
		  ((null? (cdr b)) (list (rewrite (car b) env ctx)))
		  (else (cons (rewrite (car b) env 'prim) (loop (cdr b))))))))

      (define (rewrite-all l env ctx) (if (list? l) (map (lambda (e) (rewrite e env ctx)) l) l))

      (define (rewrite x env ctx)
	(cond
	 ((symbol? x) (box ctx x env (rename x)))
	 ((not (pair? x)) x)
	 ((memq (car x) '(quote quasiquote syntax quasisyntax)) x)
	 ;; a typed operation : its arguments cast when needed , the result boxed when needed
	 ((hash-table-ref/default typed-apps x #f)
	  => (lambda (kinds)
	       (box ctx x env
		    (cond ((and (memq (car x) fixnum->flonum-ops) (pair? (cdr x)) (null? (cddr x)))
			   (list 'as 'double (typed-argument (cadr x) 'long (cdar kinds) env)))
			  (else
			   (let ((args (map (lambda (a k) (typed-argument a (car k) (cdr k) env)) (cdr x) kinds)))
			     (if (and (memq (car x) '(fx≠ fl≠)) (= (length args) 2))
				 (list 'not (cons 'orig-= args)) ; orig-≠ is a procedure : its arguments would be boxed
				 (cons (rename (car x)) args))))))))
	 ((and (memq (car x) '(lambda λ)) (pair? (cdr x)))
	  (cons (car x) (cons (declared-formals (cadr x)) (rewrite-body (cddr x) (formals-env (cadr x) env) 'obj))))
	 ((and (eq? (car x) 'define) (pair? (cdr x)) (pair? (cadr x)) (symbol? (car (cadr x))))
	  (let ((head (cons (car (cadr x)) (declared-formals (cdr (cadr x)))))
		(rt (result-type x)))
	    (append (list 'define head) (if rt (list rt) '())
		    (rewrite-body (cddr x) (formals-env (cdr (cadr x)) env) (context-of-type rt)))))
	 ((and (memq (car x) '(define <+)) (pair? (cdr x)) (symbol? (cadr x)) (pair? (cddr x)) (null? (cdddr x)))
	  (let ((t (site-type x)))
	    (if t
		;; (define x ::double e) ; (<+ x e) typed -> (define x ::double e)
		(list 'define (cadr x) t (rewrite (caddr x) env (context-of-type t)))
		(list (car x) (cadr x) (rewrite (caddr x) env 'obj)))))
	 ;; an assignment : the targets are not values (a variable , a list of variables (a b) kept as they are , the indexes
	 ;; of an access) ; the value in the context of the type of a single variable target
	 ((assignment-parts x)
	  => (lambda (parts)
	       (let* ((targets (car parts)) (e (cdr parts))
		      (single (and (= (length targets) 1) (symbol? (car targets)) (lookup (car targets) env)))
		      (re (rewrite e env (context-of-type (and (binding? single) (binding-type single)))))
		      (rts (map (lambda (tg)
				  (cond ((bracket-target? tg)
					 ;; the vector and the indexes of an access to a vector may be primitives ; the other
					 ;; accesses (bracket-apply , the overloads ...) are procedures of Scheme : values of Scheme
					 (cons (car tg) (rewrite-all (cdr tg) env (if (memq (car tg) vector-accesses) 'prim 'obj))))
					(else tg)))
				targets)))
		 (if (memq (car x) assignments-targets-first)
		     (cons (car x) (append rts (list re)))
		     (cons (car x) (cons re rts))))))
	 ;; (let name ((x init) ...) body ...)
	 ((and (eq? (car x) 'let) (pair? (cdr x)) (symbol? (cadr x)) (pair? (cddr x)) (list? (caddr x)))
	  (let* ((bindings (caddr x))
		 (bs (map (lambda (bd) (let ((s (hash-table-ref/default sites bd #f))) (and s (car s)))) bindings))
		 (env2 (append (filter (lambda (p) (cdr p))
				       (map (lambda (bd b) (cons (and (pair? bd) (car bd)) b)) bindings bs))
			       (cons (cons (cadr x) (cons 'loop bs)) env))))
	    (cons 'let (cons (cadr x) (cons (map (lambda (bd) (rewrite-binding bd env)) bindings)
					    (rewrite-body (cdddr x) env2 ctx))))))
	 ;; let let* letrec letrec*
	 ((and (memq (car x) '(let let* letrec letrec*)) (pair? (cdr x)) (list? (cadr x)))
	  (let loop ((bds (cadr x)) (env2 env) (acc '()))
	    (if (null? bds)
		(cons (car x) (cons (reverse acc) (rewrite-body (cddr x) env2 ctx)))
		(let* ((bd (car bds))
		       (s (hash-table-ref/default sites bd #f))
		       (nbd (rewrite-binding bd (if (eq? (car x) 'let) env env2))))
		  (loop (cdr bds) (if s (cons (cons (car bd) (car s)) env2) env2) (cons nbd acc))))))
	 ;; (do ((x init step) ...) (test result ...) body ...)
	 ((r7rs-do? x)
	  (let* ((vars (cadr x))
		 (env2 (append (filter (lambda (p) (cdr p))
				       (map (lambda (v) (let ((s (hash-table-ref/default sites v #f)))
							  (cons (and (pair? v) (car v)) (and s (car s)))))
					    vars))
			       env))
		 (nvars (map (lambda (v)
			       (let ((t (and (pair? v) (site-type v))))
				 (cond ((not (pair? v)) v)
				       (t (cons (car v) (cons t (cons (rewrite (cadr v) env (context-of-type t))
								      (rewrite-all (cddr v) env2 (context-of-type t))))))
				       (else (cons (car v) (cons (rewrite (cadr v) env 'obj) (rewrite-all (cddr v) env2 'obj)))))))
			     vars))
		 (test-clause (caddr x)))
	    (cons 'do (cons nvars (cons (if (pair? test-clause)
					    (cons (rewrite (car test-clause) env2 'obj) (rewrite-body (cdr test-clause) env2 ctx))
					    test-clause)
					(rewrite-body (cdddr x) env2 'prim))))))
	 ;; a class of Kawa : the parameters of its methods declared , their bodies rewritten (the fields hide the
	 ;; variables of the same name)
	 ((class-form? x)
	  (let ((env2 (append (map (lambda (n) (cons n (field-binding n))) (class-fields x)) env)))
	    (append (list (car x) (cadr x) (caddr x))
		    (map (lambda (spec)
			   (if (method-spec? spec)
			       (cons (cons (caar spec) (declared-formals (cdar spec)))
				     (rewrite-body (cdr spec) (formals-env (cdar spec) env2) 'obj))
			       spec))
			 (cdddr x)))))
	 ;; (for (init test step) body ...) of Scheme+
	 ((and (eq? (car x) 'for) (pair? (cdr x)) (list? (cadr x)) (= (length (cadr x)) 3) (list? x))
	  (let* ((clause (cadr x))
		 (env2 (body-env (list (car clause)) env)))
	    (cons 'for (cons (list (rewrite (car clause) env2 'prim) (rewrite (cadr clause) env2 'obj)
				   (rewrite (caddr clause) env2 'prim))
			     (rewrite-body (cddr x) env2 'prim)))))
	 ;; the forms whose last value is the value : the context goes to it
	 ((and (eq? (car x) 'if) (list? x) (>= (length x) 3))
	  (cons 'if (cons (rewrite (cadr x) env 'obj) (rewrite-all (cddr x) env ctx))))
	 ((and (memq (car x) '(when unless)) (list? x) (>= (length x) 2))
	  (cons (car x) (cons (rewrite (cadr x) env 'obj) (rewrite-body (cddr x) env ctx))))
	 ((and (eq? (car x) 'cond) (list? x))
	  (cons 'cond (map (lambda (c) (if (and (list? c) (pair? c) (not (memq '=> c)))
					   (cons (rewrite (car c) env 'obj) (rewrite-body (cdr c) env ctx))
					   (rewrite-all c env 'obj)))
			   (cdr x))))
	 ((and (eq? (car x) 'begin) (list? x)) (cons 'begin (rewrite-body (cdr x) env ctx)))
	 ((and (memq (car x) '(and or)) (list? x)) (cons (car x) (rewrite-all (cdr x) env ctx)))
	 ;; a call of a named let : the values of its typed variables
	 ((and (symbol? (car x)) (list? x) (let ((p (lookup (car x) env))) (and (pair? p) (eq? (car p) 'loop) p)))
	  => (lambda (p)
	       (cons (car x) (let loop ((as (cdr x)) (bs (cdr p)))
			       (cond ((null? as) '())
				     ((pair? bs) (cons (rewrite (car as) env (context-of-type (and (car bs) (binding-type (car bs)))))
						       (loop (cdr as) (cdr bs))))
				     (else (cons (rewrite (car as) env 'obj) (loop (cdr as) '()))))))))
	 ;; the accesses to a vector : the vector and the indexes may be primitives ; the value stored by vector-set! is a
	 ;; value of Scheme
	 ((and (symbol? (car x)) (list? x) (or (memq (car x) vector-accesses) (memq (car x) '(vector-ref vector-length))))
	  (box ctx x env (cons (car x) (rewrite-all (cdr x) env 'prim))))
	 ((and (eq? (car x) 'vector-set!) (list? x) (= (length x) 4))
	  (list 'vector-set! (rewrite (cadr x) env 'prim) (rewrite (caddr x) env 'prim) (rewrite (cadddr x) env 'obj)))
	 ;; a call of a procedure with typed parameters : the values of its parameters
	 ((and (symbol? (car x)) (list? x)
	       (let ((p (lookup (car x) env)))
		 (and (pair? p) (eq? (car p) 'proc)
		      (hash-table-ref/default sites (cdr (cadr (cadr p))) #f))))
	  => (lambda (bs)
	       (box ctx x env
		    (cons (car x) (let loop ((as (cdr x)) (bs bs))
				    (cond ((null? as) '())
					  ((pair? bs) (cons (rewrite (car as) env (context-of-type (binding-type (car bs))))
							    (loop (cdr as) (cdr bs))))
					  (else (cons (rewrite (car as) env 'obj) (loop (cdr as) '())))))))))
	 ;; an application , or another form : its elements need values of Scheme ; the result of a typed procedure ;
	 ;; the definitions in the body of a macro (while , for ...) are bound there
	 ((list? x) (box ctx x env (cons (if (symbol? (car x)) (rename (car x)) (rewrite (car x) env 'obj))
					 (rewrite-all (cdr x) (body-env (cdr x) env) 'obj))))
	 (else (cons (rewrite (car x) env 'obj) (rewrite (cdr x) env 'obj)))))

      ;; (x init) or (x init step) of a let -> (x ::type init ...)
      (define (rewrite-binding bd env)
	(let ((t (and (pair? bd) (site-type bd))))
	  (cond (t (cons (car bd) (cons t (rewrite-all (cdr bd) env (context-of-type t)))))
		((and (list? bd) (pair? bd)) (cons (car bd) (rewrite-all (cdr bd) env 'obj)))
		(else bd))))

      ;; the top-level forms : the requests of ::int of each top-level procedure
      (define (ints-of f)
	(let* ((name (and (pair? f) (memq (car f) '(define def)) (pair? (cdr f))
			  (cond ((symbol? (cadr f)) (cadr f))
				((and (pair? (cadr f)) (symbol? (car (cadr f)))) (car (cadr f)))
				(else #f))))
	       (p (and name (assq name int-requests))))
	  (if p (cdr p) '())))

      (let ((env (bind-body! forms '() '())))
	(for-each (lambda (f) (walk f env (ints-of f))) forms))
      (rewrite-body forms '() 'prim)) ; the top-level forms : their values are not used

    )) ; end library
