(define-library (matrix-by-vectors)
  (import (except (kawa base) ! define do if when unless *) (except (Scheme+) ·) (Scheme+ array))
  (export matrix-vect
    matrix-vect?
    matrix-vect-v
    dim-matrix-vect
    multiply-matrix-matrix
    multiply-matrix-vector
    matrix-vect-ref
    matrix-vect-set!
    matrix-vect-line-ref
    matrix-vect-line-set!
    create-matrix-vect-by-function
    vector->matrix-column
    matrix-column->vector
    display-matrix-vect
    *
    ·)
  (begin (define-record-type <matrix-vect> (matrix-vect v) matrix-vect? (v matrix-vect-v))
    (define (display-matrix-vect M)
      (when (not (matrix-vect? M)) (error "argument is not of type matrix"))
      (display (matrix-vect-v M))
      (newline))
    (define (create-matrix-vect-by-function fct lin col) (matrix-vect (create-vector-2d fct lin col)))
    (define (dim-matrix-vect M)
      (when (not (matrix-vect? M)) (error "argument is not of type matrix"))
      (define v ::<vector> (matrix-vect-v M))
      (<+ lin (vector-length v))
      (<+ col (vector-length ($bracket-apply-vector-natural$ v 0)))
      (values lin col))
    (define (multiply-matrix-matrix M1 M2)
      (<+ (n1 p1) (dim-matrix-vect M1))
      (<+ (n2 p2) (dim-matrix-vect M2))
      (when (≠ p1 n2) (error "matrix-by-vectors.* : matrix product impossible, incompatible dimensions"))
      (define v1 ::<vector> (matrix-vect-v M1))
      (define v2 ::<vector> (matrix-vect-v M2))
      (define (res i ::<long> j ::<long>)
        (define sum ::<double> 0.0)
        (for ((define k ::<long> 0) (< (long->integer k) p1) (<- k (orig-+ k 1)))
          (<- sum
            (orig-+ sum
              (orig-* (as double ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v1 i) k))
                (as double ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v2 k) j))))))
        (double->flonum sum))
      (<+ v (create-vector-2d res n1 p2))
      (matrix-vect v))
    (overload-operator * (kawa base) multiply-matrix-matrix (matrix-vect? matrix-vect?))
    (overload-operator · (Scheme+ multiply) multiply-matrix-matrix (matrix-vect? matrix-vect?))
    (define (vector->matrix-column v) (matrix-vect (vector-map (lambda (x) (make-vector 1 x)) v)))
    (define (matrix-column->vector Mc)
      (<+ v (matrix-vect-v Mc))
      (vector-map (lambda (v2 ::<vector>) ($bracket-apply-vector-natural$ v2 0)) v))
    (define (multiply-matrix-vector M v)
      (<+ Mc (vector->matrix-column v))
      (matrix-column->vector (multiply-matrix-matrix M Mc)))
    (overload-operator * multiply-matrix-vector (matrix-vect? vector?))
    (overload-operator · multiply-matrix-vector (matrix-vect? vector?))
    (define (matrix-vect-ref M lin ::<long> col ::<long>)
      (define v ::<vector> (matrix-vect-v M))
      ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v lin) col))
    (define (matrix-vect-set! M lin ::<long> col ::<long> x)
      (define v ::<vector> (matrix-vect-v M))
      (<- ($bracket-apply-vector-natural$ ($bracket-apply-vector-natural$ v lin) col) x))
    (define (matrix-vect-line-ref M lin ::<long>)
      (define v ::<vector> (matrix-vect-v M))
      ($bracket-apply-vector-natural$ v lin))
    (define (matrix-vect-line-set! M lin ::<long> vect-line)
      (define v ::<vector> (matrix-vect-v M))
      (<- ($bracket-apply-vector-natural$ v lin) vect-line))
    (overload-square-brackets matrix-vect-ref matrix-vect-set! (matrix-vect? number? number?))
    (overload-square-brackets matrix-vect-line-ref matrix-vect-line-set! (matrix-vect? number?))))
