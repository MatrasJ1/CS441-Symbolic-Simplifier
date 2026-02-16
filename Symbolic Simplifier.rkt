#lang racket
(define (fold-constants expr)
  (cond
    ;base case 1: expr is a number -> return expr
    ((number? expr) expr)
    ;base case 2: expr is a symbol -> return expr
    ((symbol? expr) expr)
    ;recursive case: if expr is a list
    ((list? expr)
      (let ((left (fold-constants (second expr)));recursive call to left subtree
            (right (fold-constants (third expr)));recursive call to right subtree
            (op (first expr)));first element of list (operator)
        ;check left and right are both numbers
        (if (and (number? left) (number? right))
            ;apply appropriate operation
            (cond
              ((eq? op '+) (+ left right))
              ((eq? op '-) (- left right))
              ((eq? op '*) (* left right))
              ((eq? op '/) (/ left right)))
            ;check if operation is commutative
            (if (and (or (eq? op '+) (eq? op '*))
                     (number? left)
                     (not (number? right))) ;right operand is symbol
                (reduce-identities (list op right left))
            (reduce-identities (list op left right))))))))
;written by ChatGPT 5.2, revised by me
(define (reduce-identities expr)
  (match expr
    ;;cases for addition identity
    [`(+ ,x 0) x]
    ;;multiplication identity
    [`(* ,x 1) x]
    ;;zero property
    [`(* ,x 0) 0]
    [`(* 0 ,x) 0]
    ;;double negation
    [`(-(- ,x)) x]
    ;;combine like terms
    [`(+ (* ,x ,a) (* ,y ,b))
     (if (and (number? a)
              (number? b)
              (equal? x y))
         `(* ,x ,(+ a b))
         expr)]
    ;;base case for any that don't match
    [_ expr]))

;;fixed logic by ChatGPT 5.2
(define (simplify expr)
  (let ((next (fold-constants expr)))
    (if (equal? next expr)
        expr
        (simplify next))))