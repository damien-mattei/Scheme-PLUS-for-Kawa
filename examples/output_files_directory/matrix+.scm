(define-library (matrix+)
  (import (except (kawa base) ! define do if when unless *) (Scheme+) (Scheme+ array))
  (export matrix
    matrix?
    matrix-v
    create-matrix-by-function
    dim-matrix
    matrix-ref
    matrix-set!
    matrix-line-ref
    matrix-line-set!
    vector->matrix-column
    matrix-column->vector
    multiply-matrix-matrix
    multiply-matrix-vector
    *)
  (begin (define-record-type <matrix> (matrix v) matrix? (v matrix-v matrix-set-v!))
    (define (create-matrix-by-function fct lin col) (matrix (create-vector-2d fct lin col)))
    (define (dim-matrix M)
      (when (not (matrix? M)) (error "argument is not of type matrix"))
      (<+ v (matrix-v M))
      (<+ lin (vector-length v))
      (<+ col (vector-length (bracket-apply v 0)))
      (values lin col))
    (define (multiply-matrix-matrix M1 M2)
      (<+ (n1 p1) (dim-matrix M1))
      (<+ (n2 p2) (dim-matrix M2))
      (when (≠ p1 n2) (error "matrix.* : matrix product impossible, incompatible dimensions"))
      (<+ v1 (matrix-v M1))
      (<+ v2 (matrix-v M2))
      (define (res i j)
        (<+ sum 0)
        (for ((<+ k 0) (< k p1) (<- k (+ k 1)))
          (<- sum (+ sum (* (bracket-apply (bracket-apply v1 i) k) (bracket-apply (bracket-apply v2 k) j)))))
        sum)
      (<+ v (create-vector-2d res n1 p2))
      (matrix v))
    (overload-operator * (kawa base) (matrix?) multiply-matrix-matrix (matrix? matrix?))
    (define (vector->matrix-column v) (matrix (vector-map (lambda (x) (make-vector 1 x)) v)))
    (define (matrix-column->vector Mc) (<+ v (matrix-v Mc)) (vector-map (lambda (v2) (bracket-apply v2 0)) v))
    (define (multiply-matrix-vector M v) (<+ Mc (vector->matrix-column v)) (matrix-column->vector (* M Mc)))
    (overload-operator * (kawa base) (vector?) multiply-matrix-vector (matrix? vector?))
    (define (matrix-ref M lin col) (<+ v (matrix-v M)) (bracket-apply (bracket-apply v lin) col))
    (define (matrix-set! M lin col x) (<+ v (matrix-v M)) (<- (bracket-apply (bracket-apply v lin) col) x))
    (define (matrix-line-ref M lin) (<+ v (matrix-v M)) (bracket-apply v lin))
    (define (matrix-line-set! M lin vect-line) (<+ v (matrix-v M)) (<- (bracket-apply v lin) vect-line))))
