(import (except (Scheme+) ·) (matrix-by-vectors))
(overload-operator + (vector?) vector-append (vector? vector?))
(require-overload-square-brackets (ℝ) matrix-vect-ref matrix-vect-set! (matrix-vect? number? number?))
(require-overload-square-brackets (vector?) matrix-vect-line-ref matrix-vect-line-set! (matrix-vect? number?))
(require-overload-operator · multiply-matrix-vector (matrix-vect? vector?))
(define pi ::<double> (orig-* 4.0 (java.lang.Math:atan 1.0)))
(define random-generator (java.util.Random 7))
(define (random #!optional k) (if k (random-generator:nextInt k) (random-generator:nextDouble)))
(define (current-inexact-milliseconds) (exact->inexact (java.lang.System:currentTimeMillis)))
(define (uniform-dummy dummy1 dummy2) ::<double> (orig-+ -1.0 (orig-* (as double (random)) 2.0)))
(define (uniform-interval inf ::<double> sup ::<double>)
  ::<double>
  (define gap ::<double> (orig-- sup inf))
  (orig-+ inf (orig-* gap (as double (random)))))
(overload-procedure uniform uniform-interval (real? real?))
(define (σ z̃ ::<double>) ::<double> (orig-/ 1.0 (orig-+ 1.0 (java.lang.Math:exp (orig-- z̃)))))
(define (der_tanh z ::<double> z̃) ::<double> (orig-- 1.0 (orig-* z z)))
(define (der_σ z ::<double> z̃) ::<double> (orig-* z (orig-- 1.0 z)))
(define (der_atan z z̃ ::<double>) ::<double> (orig-/ 1.0 (orig-+ 1.0 (orig-* z̃ z̃))))
(define-simple-class ReseauRetroPropagation
  ()
  (nc)
  (nbiter)
  (ηₛ)
  (activation_function_hidden_layer)
  (activation_function_output_layer)
  (activation_function_hidden_layer_derivative)
  (activation_function_output_layer_derivative)
  (mesure-temps)
  (z)
  (z̃)
  (M)
  (ᐁ)
  (eror init: 0.0)
  ((*init* nc0 nbiter0 ηₛ0 hidden output hidden-derivative output-derivative mesure-temps0)
    (set! nc nc0)
    (set! nbiter nbiter0)
    (set! ηₛ ηₛ0)
    (set! activation_function_hidden_layer hidden)
    (set! activation_function_output_layer output)
    (set! activation_function_hidden_layer_derivative hidden-derivative)
    (set! activation_function_output_layer_derivative output-derivative)
    (set! mesure-temps mesure-temps0)
    (<+ lnc (vector-length nc))
    (<-vector-vector* z (vector-map (lambda (lg) (make-vector lg 0.0)) nc))
    (display "z=")
    (display z)
    (newline)
    (<-vector-vector* z̃ (vector-map (lambda (lg) (make-vector lg 0.0)) nc))
    (display "z̃=")
    (display z̃)
    (newline)
    (<-vector-vector* M (make-vector (long->integer (orig-- (as long lnc) 1))))
    (for-each-in (n (in-range (long->integer (orig-- (as long lnc) 1))))
      (<- ($bracket-apply-vector$ M n)
        (create-matrix-vect-by-function uniform-dummy (bracket-apply nc n + 1) (+ (bracket-apply nc n) 1))))
    (display "M=")
    (display M)
    (newline)
    (newline)
    (<-vector-vector* ᐁ (vector-map (lambda (lg) (make-vector lg 0.0)) nc))
    (display "ᐁ=")
    (display ᐁ)
    (newline)
    (display "nbiter=")
    (display nbiter)
    (newline))
  ((accepte_et_propage x ::<vector>)
    (when (orig-≠ (as long (vector-length x)) (as long (vector-length ($bracket-apply-vector-natural$ z 0))))
      (display "accepte_et_propage : Mauvais nombre d'entrées !")
      (newline)
      (exit #f))
    (<-vector-vector* ($bracket-apply-vector-natural$ z 0) x)
    (<+ n (vector-length z))
    (declare z_1)
    (declare i)
    (for ((<- i 0) (orig-< (as long i) (orig-- (as long n) 2)) (<- i (long->integer (orig-+ (as long i) 1))))
      (<-vector-vector* z_1 (vector-append #(1.0) ($bracket-apply-vector-natural$ z i)))
      (<- ($bracket-apply-vector-natural$ z̃ i + 1) (multiply-matrix-vector ($bracket-apply-vector-natural$ M i) z_1))
      (<-vector-vector* ($bracket-apply-vector-natural$ z i + 1)
        (vector-map activation_function_hidden_layer ($bracket-apply-vector-natural$ z̃ i + 1))))
    (<-vector-vector* z_1 (vector-append #(1.0) ($bracket-apply-vector-natural$ z i)))
    (<- ($bracket-apply-vector-natural$ z̃ i + 1) (multiply-matrix-vector ($bracket-apply-vector-natural$ M i) z_1))
    (<-vector-vector* ($bracket-apply-vector-natural$ z i + 1)
      (vector-map activation_function_output_layer ($bracket-apply-vector-natural$ z̃ i + 1))))
  ((apprentissage Lexemples ::<vector>)
    (<+ ip 0)
    (declare x y)
    (declare temps-debut temps-fin)
    (when mesure-temps (<- temps-debut (current-inexact-milliseconds)))
    (for-each-in (it (in-range nbiter))
      (when (orig-= (modulo (as long it) 1000) 0)
        (display "it=")
        (display it)
        (newline)
        (when (and mesure-temps (orig-> (as long it) 0))
          (<- temps-fin (current-inexact-milliseconds))
          (display "temps écoulé pour les 1000 dernières itérations (ms) : ")
          (display (double->flonum (orig-- (as double temps-fin) (as double temps-debut))))
          (newline)
          (<- temps-debut temps-fin)))
      (<- x (car ($bracket-apply-vector-natural$ Lexemples ip)))
      (<- y (cdr ($bracket-apply-vector-natural$ Lexemples ip)))
      (accepte_et_propage x)
      (<+ i i_output_layer (long->integer (orig-- (vector-length z) 1)))
      (<+ ns (vector-length ($bracket-apply-vector-natural$ z i)))
      (for-each-in (k (in-range ns))
        (<- ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i) k)
          (- ($bracket-apply-vector-natural$ y k)
            ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ z i) k))))
      (<+ მzⳆმz̃ activation_function_output_layer_derivative)
      (modification_des_poids ($bracket-apply-vector-integer$ M i - 1)
        ηₛ
        ($bracket-apply-vector-integer$ z i - 1)
        ($bracket-apply-vector-natural$ z i)
        ($bracket-apply-vector-natural$ z̃ i)
        ($bracket-apply-vector-natural$ ᐁ i)
        მzⳆმz̃)
      (<- მzⳆმz̃ activation_function_hidden_layer_derivative)
      (for-each-in (i (reversed (in-range 1 i_output_layer)))
        (<+ nc1 (vector-length ($bracket-apply-vector-natural$ z i)))
        (<+ ns1 (vector-length ($bracket-apply-vector-natural$ z i + 1)))
        (for-each-in (j (in-range nc1))
          (define sum ::<double> 0.0)
          (for-each-in (k (in-range ns1))
            (<- sum
              (orig-+ sum
                (orig-*
                  (as double
                    (მzⳆმz̃ ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ z i + 1) k)
                      ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ z̃ i + 1) k)))
                  (as double
                    ($bracket-apply-overloaded$
                      ((matrix-vect-line-ref matrix-vect-line-set! 1) (matrix-vect-ref matrix-vect-set! 2))
                      ($bracket-apply-vector-natural$ M i)
                      k
                      (long->integer (orig-+ (as long j) 1))))
                  (as double ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i + 1) k))))))
          (<- ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i) j) (double->flonum sum)))
        (modification_des_poids ($bracket-apply-vector-integer$ M i - 1)
          ηₛ
          ($bracket-apply-vector-integer$ z i - 1)
          ($bracket-apply-vector-natural$ z i)
          ($bracket-apply-vector-natural$ z̃ i)
          ($bracket-apply-vector-natural$ ᐁ i)
          მzⳆმz̃))
      (<- ip (random (vector-length Lexemples)))))
  ((modification_des_poids M_i_o
     η
     ::<double>
     z_input
     ::<vector>
     z_output
     ::<vector>
     z̃_output
     ::<vector>
     ᐁ_i_o
     ::<vector>
     მzⳆმz̃)
    (<+ (len_layer_output len_layer_input_plus1forBias) (dim-matrix-vect M_i_o))
    (<+ len_layer_input (- len_layer_input_plus1forBias 1))
    (for-each-in (j (in-range len_layer_output))
      (for-each-in (i (in-range len_layer_input))
        (<-
          ($bracket-apply-overloaded$
            ((matrix-vect-line-ref matrix-vect-line-set! 1) (matrix-vect-ref matrix-vect-set! 2))
            M_i_o
            j
            (long->integer (orig-+ (as long i) 1)))
          (double->flonum
            (orig-+
              (as double
                ($bracket-apply-overloaded$
                  ((matrix-vect-line-ref matrix-vect-line-set! 1) (matrix-vect-ref matrix-vect-set! 2))
                  M_i_o
                  j
                  (long->integer (orig-+ (as long i) 1))))
              (orig-* η
                (as double ($bracket-apply-vector-natural$ z_input i))
                (as double
                  (მzⳆმz̃ ($bracket-apply-vector-natural$ z_output j) ($bracket-apply-vector-natural$ z̃_output j)))
                (as double ($bracket-apply-vector-natural$ ᐁ_i_o j)))))))
      (<-
        ($bracket-apply-overloaded$
          ((matrix-vect-line-ref matrix-vect-line-set! 1) (matrix-vect-ref matrix-vect-set! 2))
          M_i_o
          j
          0)
        (double->flonum
          (orig-+
            (as double
              ($bracket-apply-overloaded$
                ((matrix-vect-line-ref matrix-vect-line-set! 1) (matrix-vect-ref matrix-vect-set! 2))
                M_i_o
                j
                0))
            (orig-* η
              1.0
              (as double
                (მzⳆმz̃ ($bracket-apply-vector-natural$ z_output j) ($bracket-apply-vector-natural$ z̃_output j)))
              (as double ($bracket-apply-vector-natural$ ᐁ_i_o j))))))))
  ((test Lexemples)
    (display "Test des exemples :")
    (newline)
    (define err ::<double> 0.0)
    (declare entree sortie_attendue ᐁ1)
    (for-each-in (entree-sortie_attendue (vector->list Lexemples))
      (<- entree (car entree-sortie_attendue))
      (<- sortie_attendue (cdr entree-sortie_attendue))
      (accepte_et_propage entree)
      (format #t
        "~a --> ~a : on attendait ~a~%"
        entree
        ($bracket-apply-vector-integer$ z (vector-length z) - 1)
        sortie_attendue)
      (<- ᐁ1
        (- ($bracket-apply-vector-natural$ sortie_attendue 0)
          ($bracket-apply-vector-natural$ ($bracket-apply-vector-integer$ z (vector-length z) - 1) 0)))
      (<- err (orig-+ err (orig-* (as double ᐁ1) (as double ᐁ1)))))
    (<- err (orig-* err 0.5))
    (display "Error on examples=")
    (display (double->flonum err))
    (newline)))
(define
  (make-ReseauRetroPropagation #!key
    (nc #(2 3 1))
    (nbiter 10000)
    (ηₛ 1.0)
    (activation_function_hidden_layer tanh)
    (activation_function_output_layer tanh)
    (activation_function_hidden_layer_derivative der_tanh)
    (activation_function_output_layer_derivative der_tanh)
    (mesure-temps #f))
  (ReseauRetroPropagation nc
    nbiter
    ηₛ
    activation_function_hidden_layer
    activation_function_output_layer
    activation_function_hidden_layer_derivative
    activation_function_output_layer_derivative
    mesure-temps))
(newline)
(display "################## NOT ##################")
(newline)
(<+ r1
  (make-ReseauRetroPropagation nc:
    #(1 2 1)
    nbiter:
    5000
    |ηₛ|:
    10.0
    activation_function_hidden_layer:
    σ
    activation_function_output_layer:
    σ
    activation_function_hidden_layer_derivative:
    der_σ
    activation_function_output_layer_derivative:
    der_σ))
(<+ Lexemples1 #((#(1.0) . #(0.0)) (#(0.0) . #(1.0))))
(r1:apprentissage Lexemples1)
(r1:test Lexemples1)
(newline)
(display "################## XOR ##################")
(newline)
(<+ r2
  (make-ReseauRetroPropagation nc:
    #(2 8 1)
    nbiter:
    250000
    |ηₛ|:
    0.1
    activation_function_hidden_layer:
    σ
    activation_function_output_layer:
    σ
    activation_function_hidden_layer_derivative:
    der_σ
    activation_function_output_layer_derivative:
    der_σ))
(<+ Lexemples2 #((#(1.0 0.0) . #(1.0)) (#(0.0 0.0) . #(0.0)) (#(0.0 1.0) . #(1.0)) (#(1.0 1.0) . #(0.0))))
(r2:apprentissage Lexemples2)
(r2:test Lexemples2)
(newline)
(display "################## SINUS - SINE ##################")
(newline)
(<+ r3
  (make-ReseauRetroPropagation nc:
    #(1 70 70 1)
    nbiter:
    50000
    |ηₛ|:
    0.01
    activation_function_hidden_layer:
    atan
    activation_function_output_layer:
    tanh
    activation_function_hidden_layer_derivative:
    der_atan
    activation_function_output_layer_derivative:
    der_tanh
    mesure-temps:
    #t))
(<+ Llearning
  (vector-map (lambda (x) (cons (vector x) (vector (sin x))))
    (list->vector (map (lambda (n) (uniform (double->flonum (orig-- pi)) (double->flonum pi))) (in-range 10000)))))
(<+ Ltest
  (vector-map (lambda (x) (cons (vector x) (vector (sin x))))
    (list->vector
      (map (lambda (n) (uniform (double->flonum (orig-/ (orig-- pi) 2.0)) (double->flonum (orig-/ pi 2.0))))
        (in-range 10)))))
(r3:apprentissage Llearning)
(r3:test Ltest)
(newline)
