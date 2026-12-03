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
      (define v ::<vector> (matrix-v M))
      (<+ lin (vector-length v))
      (<+ col (vector-length ($bracket-apply-vector-natural$ v 0)))
      (values lin col))
    (define (multiply-matrix-matrix M1 M2)
      (<+ (n1 p1) (dim-matrix M1))
      (<+ (n2 p2) (dim-matrix M2))
      (when (≠ p1 n2) (error "matrix.* : matrix product impossible, incompatible dimensions"))
      (define v1 ::<vector> (matrix-v M1))
      (define v2 ::<vector> (matrix-v M2))
      (define (res i ::<long> j ::<long>)
        (define sum ::<double> 0.0)
        (for ((define k ::<long> 0) (< (long->integer k) p1) (<- k (orig-+ k 1)))
          (<- sum
            (orig-+ sum
              (orig-* (as double ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v1 i) k))
                (as double ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v2 k) j))))))
        (double->flonum sum))
      (<+ v (create-vector-2d res n1 p2))
      (matrix v))
    (overload-operator * (kawa base) (matrix?) multiply-matrix-matrix (matrix? matrix?))
    (define (vector->matrix-column v) (matrix (vector-map (lambda (x) (make-vector 1 x)) v)))
    (define (matrix-column->vector Mc)
      (<+ v (matrix-v Mc))
      (vector-map (lambda (v2 ::<vector>) ($bracket-apply-vector-natural$ v2 0)) v))
    (define (multiply-matrix-vector M v)
      (<+ Mc (vector->matrix-column v))
      (matrix-column->vector (multiply-matrix-matrix M Mc)))
    (overload-operator * (kawa base) (vector?) multiply-matrix-vector (matrix? vector?))
    (define (matrix-ref M lin ::<long> col ::<long>)
      (define v ::<vector> (matrix-v M))
      ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v lin) col))
    (define (matrix-set! M lin ::<long> col ::<long> x)
      (define v ::<vector> (matrix-v M))
      (<- ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v lin) col) x))
    (define (matrix-line-ref M lin ::<long>) (define v ::<vector> (matrix-v M)) ($bracket-apply-vector-natural$ v lin))
    (define (matrix-line-set! M lin ::<long> vect-line)
      (define v ::<vector> (matrix-v M))
      (<- ($bracket-apply-vector-natural$ v lin) vect-line))))
