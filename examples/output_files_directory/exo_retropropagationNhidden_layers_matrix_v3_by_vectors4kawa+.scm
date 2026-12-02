(import (except (Scheme+) ·) (matrix-by-vectors))
(overload-operator + (vector?) vector-append (vector? vector?))
(define pi (* 4.0 (atan 1.0)))
(define random-generator (java.util.Random 7))
(define (random #!optional k) (if k (random-generator:nextInt k) (random-generator:nextDouble)))
(define (current-inexact-milliseconds) (exact->inexact (java.lang.System:currentTimeMillis)))
(define (uniform-dummy dummy1 dummy2) (+ -1.0 (* (random) 2.0)))
(define (uniform-interval inf sup) (<+ gap (- sup inf)) (+ inf (· gap (random))))
(overload-procedure uniform uniform-interval (real? real?))
(define (σ z̃) (/ 1.0 (+ 1.0 (exp (- z̃)))))
(define (der_tanh z z̃) (- 1.0 (** z 2)))
(define (der_σ z z̃) (· z (- 1.0 z)))
(define (der_atan z z̃) (/ 1.0 (+ 1.0 (** z̃ 2))))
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
    (<- z (vector-map (lambda (lg) (make-vector lg 0)) nc))
    (display "z=")
    (display z)
    (newline)
    (<- z̃ (vector-map (lambda (lg) (make-vector lg 0)) nc))
    (display "z̃=")
    (display z̃)
    (newline)
    (<- M (make-vector (- lnc 1)))
    (for-each-in (n (in-range (- lnc 1)))
      (<- (bracket-apply M n)
        (create-matrix-vect-by-function uniform-dummy (bracket-apply nc n + 1) (+ (bracket-apply nc n) 1))))
    (display "M=")
    (display M)
    (newline)
    (newline)
    (<- ᐁ (vector-map (lambda (lg) (make-vector lg 0.0)) nc))
    (display "ᐁ=")
    (display ᐁ)
    (newline)
    (display "nbiter=")
    (display nbiter)
    (newline))
  ((accepte_et_propage x)
    (when (≠ (vector-length x) (vector-length (bracket-apply z 0)))
      (display "accepte_et_propage : Mauvais nombre d'entrées !")
      (newline)
      (exit #f))
    (<- (bracket-apply z 0) x)
    (<+ n (vector-length z))
    (declare z_1)
    (declare i)
    (for ((<- i 0) (< i (- n 2)) (<- i (+ i 1)))
      (<- z_1 (+ #(1.0) (bracket-apply z i)))
      (<- (bracket-apply z̃ i + 1) (· (bracket-apply M i) z_1))
      (<- (bracket-apply z i + 1) (vector-map activation_function_hidden_layer (bracket-apply z̃ i + 1))))
    (<- z_1 (+ #(1.0) (bracket-apply z i)))
    (<- (bracket-apply z̃ i + 1) (· (bracket-apply M i) z_1))
    (<- (bracket-apply z i + 1) (vector-map activation_function_output_layer (bracket-apply z̃ i + 1))))
  ((apprentissage Lexemples)
    (<+ ip 0)
    (declare x y)
    (declare temps-debut temps-fin)
    (when mesure-temps (<- temps-debut (current-inexact-milliseconds)))
    (for-each-in (it (in-range nbiter))
      (when (= (% it 1000) 0)
        (display "it=")
        (display it)
        (newline)
        (when (and mesure-temps (> it 0))
          (<- temps-fin (current-inexact-milliseconds))
          (display "temps écoulé pour les 1000 dernières itérations (ms) : ")
          (display (- temps-fin temps-debut))
          (newline)
          (<- temps-debut temps-fin)))
      (<- x (car (bracket-apply Lexemples ip)))
      (<- y (cdr (bracket-apply Lexemples ip)))
      (accepte_et_propage x)
      (<+ i i_output_layer (- (vector-length z) 1))
      (<+ ns (vector-length (bracket-apply z i)))
      (for-each-in (k (in-range ns))
        (<- (bracket-apply (bracket-apply ᐁ i) k) (- (bracket-apply y k) (bracket-apply (bracket-apply z i) k))))
      (<+ მzⳆმz̃ activation_function_output_layer_derivative)
      (modification_des_poids (bracket-apply M i - 1)
        ηₛ
        (bracket-apply z i - 1)
        (bracket-apply z i)
        (bracket-apply z̃ i)
        (bracket-apply ᐁ i)
        მzⳆმz̃)
      (<- მzⳆმz̃ activation_function_hidden_layer_derivative)
      (for-each-in (i (reversed (in-range 1 i_output_layer)))
        (<+ nc1 (vector-length (bracket-apply z i)))
        (<+ ns1 (vector-length (bracket-apply z i + 1)))
        (for-each-in (j (in-range nc1))
          (<+ sum 0.0)
          (for-each-in (k (in-range ns1))
            (<- sum
              (+ sum
                (· (მzⳆმz̃ (bracket-apply (bracket-apply z i + 1) k) (bracket-apply (bracket-apply z̃ i + 1) k))
                  (bracket-apply (bracket-apply M i) k (+ j 1))
                  (bracket-apply (bracket-apply ᐁ i + 1) k)))))
          (<- (bracket-apply (bracket-apply ᐁ i) j) sum))
        (modification_des_poids (bracket-apply M i - 1)
          ηₛ
          (bracket-apply z i - 1)
          (bracket-apply z i)
          (bracket-apply z̃ i)
          (bracket-apply ᐁ i)
          მzⳆმz̃))
      (<- ip (random (vector-length Lexemples)))))
  ((modification_des_poids M_i_o η z_input z_output z̃_output ᐁ_i_o მzⳆმz̃)
    (<+ (len_layer_output len_layer_input_plus1forBias) (dim-matrix-vect M_i_o))
    (<+ len_layer_input (- len_layer_input_plus1forBias 1))
    (for-each-in (j (in-range len_layer_output))
      (for-each-in (i (in-range len_layer_input))
        (<- (bracket-apply M_i_o j (+ i 1))
          (+ (bracket-apply M_i_o j (+ i 1))
            (· η
              (bracket-apply z_input i)
              (მzⳆმz̃ (bracket-apply z_output j) (bracket-apply z̃_output j))
              (bracket-apply ᐁ_i_o j)))))
      (<- (bracket-apply M_i_o j 0)
        (+ (bracket-apply M_i_o j 0)
          (* η 1.0 (მzⳆმz̃ (bracket-apply z_output j) (bracket-apply z̃_output j)) (bracket-apply ᐁ_i_o j))))))
  ((test Lexemples)
    (display "Test des exemples :")
    (newline)
    (<+ err 0.0)
    (declare entree sortie_attendue ᐁ1)
    (for-each-in (entree-sortie_attendue (vector->list Lexemples))
      (<- entree (car entree-sortie_attendue))
      (<- sortie_attendue (cdr entree-sortie_attendue))
      (accepte_et_propage entree)
      (format #t "~a --> ~a : on attendait ~a~%" entree (bracket-apply z (vector-length z) - 1) sortie_attendue)
      (<- ᐁ1 (- (bracket-apply sortie_attendue 0) (bracket-apply (bracket-apply z (vector-length z) - 1) 0)))
      (<- err (+ err (** ᐁ1 2))))
    (<- err (* err 0.5))
    (display "Error on examples=")
    (display err)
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
    (list->vector (map (lambda (n) (uniform (- pi) pi)) (in-range 10000)))))
(<+ Ltest
  (vector-map (lambda (x) (cons (vector x) (vector (sin x))))
    (list->vector (map (lambda (n) (uniform (/ (- pi) 2) (/ pi 2))) (in-range 10)))))
(r3:apprentissage Llearning)
(r3:test Ltest)
(newline)
