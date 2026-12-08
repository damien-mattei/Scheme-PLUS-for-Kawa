(import (Scheme+) (matrix+))
(overload-operator + (vector?) vector-append (vector? vector?))
(require-overload-operator * (vector?) multiply-matrix-vector (matrix? vector?))
(overload-square-brackets (ℝ) matrix-ref matrix-set! (matrix? number? number?))
(overload-square-brackets (vector?) matrix-line-ref matrix-line-set! (matrix? number?))
(define (random-integer n) (exact (floor (* n (java.lang.Math:random)))))
(define (random-real x) (* x (java.lang.Math:random)))
(overload-procedure random (ℕ) random-integer (ℕ))
(overload-procedure random (ℝ) random-real (ℝ))
(define (uniform-dummy dummy1 dummy2) ::<double> (orig-+ -1.0 (as double (random-real 2.0))))
(define (uniform-interval inf ::<double> sup ::<double>)
  ::<double>
  (define gap ::<double> (orig-- sup inf))
  (orig-+ inf (as double (random-real (double->flonum (orig-* gap 1.0))))))
(define (σ z̃ ::<double>) ::<double> (orig-/ 1.0 (orig-+ 1.0 (java.lang.Math:exp (orig-- z̃)))))
(define (der_tanh z ::<double> z̃) ::<double> (orig-- 1.0 (orig-* z z)))
(define (der_σ z ::<double> z̃) ::<double> (orig-* z (orig-- 1.0 z)))
(define (der_atan z z̃ ::<double>) ::<double> (orig-/ 1.0 (orig-+ 1.0 (orig-* z̃ z̃))))
(define
  (modification_des_poids M_i_o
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
  (<+ (len_layer_output len_layer_input_plus1forBias) (dim-matrix M_i_o))
  (<+ len_layer_input (- len_layer_input_plus1forBias 1))
  (for-each-in (j (in-range len_layer_output))
    (for-each-in (i (in-range len_layer_input))
      (<-
        ($bracket-apply-overloaded$ ((matrix-line-ref matrix-line-set! 1) (matrix-ref matrix-set! 2))
          M_i_o
          j
          (long->integer (orig-+ (as long i) 1)))
        (double->flonum
          (orig-+
            (as double
              ($bracket-apply-overloaded$ ((matrix-line-ref matrix-line-set! 1) (matrix-ref matrix-set! 2))
                M_i_o
                j
                (long->integer (orig-+ (as long i) 1))))
            (orig-* η
              (as double ($bracket-apply-vector-natural$ z_input i))
              (as double
                (მzⳆმz̃ ($bracket-apply-vector-natural$ z_output j) ($bracket-apply-vector-natural$ z̃_output j)))
              (as double ($bracket-apply-vector-natural$ ᐁ_i_o j)))))))
    (<- ($bracket-apply-overloaded$ ((matrix-line-ref matrix-line-set! 1) (matrix-ref matrix-set! 2)) M_i_o j 0)
      (double->flonum
        (orig-+
          (as double
            ($bracket-apply-overloaded$ ((matrix-line-ref matrix-line-set! 1) (matrix-ref matrix-set! 2)) M_i_o j 0))
          (orig-* η
            1.0
            (as double
              (მzⳆმz̃ ($bracket-apply-vector-natural$ z_output j) ($bracket-apply-vector-natural$ z̃_output j)))
            (as double ($bracket-apply-vector-natural$ ᐁ_i_o j))))))))
(define-record-type ReseauRetroPropagation
  (new-ReseauRetroPropagation nbiter
    ηₛ
    activation_function_hidden_layer
    activation_function_output_layer
    activation_function_hidden_layer_derivative
    activation_function_output_layer_derivative)
  ReseauRetroPropagation?
  (nbiter nbp-get-nbiter nbp-set-nbiter!)
  (ηₛ nbp-get-ηₛ)
  (activation_function_hidden_layer nbp-get-activation_function_hidden_layer)
  (activation_function_output_layer nbp-get-activation_function_output_layer)
  (activation_function_hidden_layer_derivative nbp-get-activation_function_hidden_layer_derivative)
  (activation_function_output_layer_derivative nbp-get-activation_function_output_layer_derivative)
  (z nbp-get-z nbp-set-z!)
  (z̃ nbp-get-z̃ nbp-set-z̃!)
  (M nbp-get-M nbp-set-M!)
  (ᐁ nbp-get-ᐁ nbp-set-ᐁ!))
(define
  (make-ReseauRetroPropagation #!key
    (nbiter 3)
    (ηₛ 1.0)
    activation_function_hidden_layer
    activation_function_output_layer
    activation_function_hidden_layer_derivative
    activation_function_output_layer_derivative)
  (new-ReseauRetroPropagation nbiter
    ηₛ
    activation_function_hidden_layer
    activation_function_output_layer
    activation_function_hidden_layer_derivative
    activation_function_output_layer_derivative))
(define (init-reseau nc ::<vector> nbp)
  (display "init-reseau : nc=")
  (display nc)
  (newline)
  (<+ lnc (vector-length nc))
  (define (make-vector-zero lg) (make-vector lg 0.0))
  (declare z z̃ M ᐁ)
  (<+ nbiter (nbp-get-nbiter nbp))
  (<-vector-vector* z (vector-map make-vector-zero nc))
  (display "z=")
  (display z)
  (newline)
  (<-vector-vector* z̃ (vector-map make-vector-zero nc))
  (display "z̃=")
  (display z̃)
  (newline)
  (<-vector-vector* M (make-vector (long->integer (orig-- (as long lnc) 1))))
  (for-each-in (n (in-range (long->integer (orig-- (as long lnc) 1))))
    (<- ($bracket-apply-vector$ M n)
      (create-matrix-by-function uniform-dummy (bracket-apply nc n + 1) (+ (bracket-apply nc n) 1))))
  (display "M=")
  (display M)
  (newline)
  (<-vector-vector* ᐁ (vector-map make-vector-zero nc))
  (display "ᐁ=")
  (display ᐁ)
  (newline)
  (display "nbiter=")
  (display nbiter)
  (newline)
  (nbp-set-z! nbp z)
  (nbp-set-z̃! nbp z̃)
  (nbp-set-M! nbp M)
  (nbp-set-ᐁ! nbp ᐁ))
(define (accepte_et_propage x ::<vector> nbp)
  (define z ::<vector> (nbp-get-z nbp))
  (when (orig-≠ (as long (vector-length x)) (as long (vector-length ($bracket-apply-vector-natural$ z 0))))
    (display "Mauvais nombre d'entrées !")
    (newline)
    (exit #f))
  (<-vector-vector* ($bracket-apply-vector-natural$ z 0) x)
  (<+ n (vector-length z))
  (declare z_1)
  (define z̃ ::<vector> (nbp-get-z̃ nbp))
  (define M ::<vector> (nbp-get-M nbp))
  (<+ activation_function_hidden_layer (nbp-get-activation_function_hidden_layer nbp))
  (define (activation_function_hidden_layer_indexed z̃) (activation_function_hidden_layer z̃))
  (<+ activation_function_output_layer (nbp-get-activation_function_output_layer nbp))
  (define (activation_function_output_layer_indexed z̃) (activation_function_output_layer z̃))
  (declare i)
  (for ((<- i 0) (orig-< (as long i) (orig-- (as long n) 2)) (<- i (long->integer (orig-+ (as long i) 1))))
    (<-vector-vector* z_1 (vector-append #(1.0) ($bracket-apply-vector-natural$ z i)))
    (<-vector-vector* ($bracket-apply-vector-natural$ z̃ i + 1)
      (multiply-matrix-vector ($bracket-apply-vector-natural$ M i) z_1))
    (<-vector-vector* ($bracket-apply-vector-natural$ z i + 1)
      (vector-map activation_function_hidden_layer_indexed ($bracket-apply-vector-natural$ z̃ i + 1))))
  (<-vector-vector* z_1 (vector-append #(1.0) ($bracket-apply-vector-natural$ z i)))
  (<-vector-vector* ($bracket-apply-vector-natural$ z̃ i + 1)
    (multiply-matrix-vector ($bracket-apply-vector-natural$ M i) z_1))
  (<-vector-vector* ($bracket-apply-vector-natural$ z i + 1)
    (vector-map activation_function_output_layer_indexed ($bracket-apply-vector-natural$ z̃ i + 1)))
  (nbp-set-z! nbp z)
  (nbp-set-z̃! nbp z̃))
(define (apprentissage Lexemples ::<vector> nbp)
  (<+ ip 0)
  (define z ::<vector> (nbp-get-z nbp))
  (define z̃ ::<vector> (nbp-get-z̃ nbp))
  (define M ::<vector> (nbp-get-M nbp))
  (define ᐁ ::<vector> (nbp-get-ᐁ nbp))
  (<+ activation_function_output_layer_derivative (nbp-get-activation_function_output_layer_derivative nbp))
  (<+ activation_function_hidden_layer_derivative (nbp-get-activation_function_hidden_layer_derivative nbp))
  (<+ ηₛ (nbp-get-ηₛ nbp))
  (<+ nbiter (nbp-get-nbiter nbp))
  (declare x y)
  (for-each-in (it (in-range nbiter))
    (when (orig-= (modulo (as long it) 1000) 0) (display it) (newline))
    (<- x (car ($bracket-apply-vector-natural$ Lexemples ip)))
    (<- y (cdr ($bracket-apply-vector-natural$ Lexemples ip)))
    (accepte_et_propage x nbp)
    (<+ i i_output_layer (long->integer (orig-- (vector-length z) 1)))
    (<+ ns (vector-length ($bracket-apply-vector-natural$ z i)))
    (for-each-in (k (in-range ns))
      (<- ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i) k)
        (- ($bracket-apply-vector-natural$ y k) ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ z i) k))))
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
      (<+ nc (vector-length ($bracket-apply-vector-natural$ z i)))
      (<+ ns (vector-length ($bracket-apply-vector-natural$ z i + 1)))
      (for-each-in (j (in-range nc))
        (<- ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i) j) 0.0)
        (for-each-in (k (in-range ns))
          (<- ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i) j)
            (double->flonum
              (orig-+ (as double ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i) j))
                (orig-*
                  (as double
                    (მzⳆმz̃ ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ z i + 1) k)
                      ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ z̃ i + 1) k)))
                  (as double
                    ($bracket-apply-overloaded$ ((matrix-line-ref matrix-line-set! 1) (matrix-ref matrix-set! 2))
                      ($bracket-apply-vector-natural$ M i)
                      k
                      (long->integer (orig-+ (as long j) 1))))
                  (as double ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ ᐁ i + 1) k))))))))
      (modification_des_poids ($bracket-apply-vector-integer$ M i - 1)
        ηₛ
        ($bracket-apply-vector-integer$ z i - 1)
        ($bracket-apply-vector-natural$ z i)
        ($bracket-apply-vector-natural$ z̃ i)
        ($bracket-apply-vector-natural$ ᐁ i)
        მzⳆმz̃))
    (<- ip (random-integer (vector-length Lexemples))))
  (nbp-set-z! nbp z)
  (nbp-set-z̃! nbp z̃)
  (nbp-set-M! nbp M)
  (nbp-set-ᐁ! nbp ᐁ))
(define (test Lexemples nbp)
  (define z ::<vector> (nbp-get-z nbp))
  (display "Test des exemples :")
  (newline)
  (define err ::<double> 0.0)
  (declare entree sortie_attendue ᐁ)
  (for-each-in (entree-sortie_attendue (vector->list Lexemples))
    (<- entree (car entree-sortie_attendue))
    (<- sortie_attendue (cdr entree-sortie_attendue))
    (accepte_et_propage entree nbp)
    (format #t
      "~a --> ~a : on attendait ~a~%"
      entree
      ($bracket-apply-vector-integer$ z (vector-length z) - 1)
      sortie_attendue)
    (<- ᐁ
      (- ($bracket-apply-vector-natural$ sortie_attendue 0)
        ($bracket-apply-vector-natural$ ($bracket-apply-vector-integer$ z (vector-length z) - 1) 0)))
    (<- err (orig-+ err (orig-* (as double ᐁ) (as double ᐁ)))))
  (<- err (orig-* err 0.5))
  (display "Error on examples=")
  (display (double->flonum err))
  (newline))
(display "################## NOT ##################")
(newline)
(<+ r1
  (make-ReseauRetroPropagation nbiter:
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
(init-reseau #(1 2 1) r1)
(apprentissage Lexemples1 r1)
(test Lexemples1 r1)
(newline)
(display "################## XOR ##################")
(newline)
(<+ r2
  (make-ReseauRetroPropagation nbiter:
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
(init-reseau #(2 8 1) r2)
(apprentissage Lexemples2 r2)
(test Lexemples2 r2)
(newline)
(display "################## SINE ##################")
(newline)
(<+ r3
  (make-ReseauRetroPropagation nbiter:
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
    der_tanh))
(declare pi)
(<- pi (* 4 (atan 1)))
(<+ Llearning
  (vector-map (lambda (x) (cons (vector x) (vector (sin x))))
    (list->vector (map (lambda (n) (double->flonum (uniform-interval (- pi) pi))) (in-range 10000)))))
(init-reseau #(1 70 70 1) r3)
(<+ Ltest
  (vector-map (lambda (x) (cons (vector x) (vector (sin x))))
    (list->vector (map (lambda (n) (double->flonum (uniform-interval (/ (- pi) 2) (/ pi 2)))) (in-range 10)))))
(apprentissage Llearning r3)
(test Ltest r3)
(newline)
