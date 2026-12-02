;; run-test.scm

;; Kawa Scheme version

;; run one test of Scheme+ for Kawa , converted by curly-infix2prefix4kawa.scm , under SRFI 64 : the failed checks are
;; printed , then the numbers of checks passed and failed ; the exit code is the number of failed checks (255 at most).
;; usage (from the directory tests , the libraries of Scheme+ compiled and in the classpath) :
;;   kawa run-test.scm name converted-file.scm
;;   kawa run-test.scm name --class class-name     (the converted file compiled by kawa -C , in the classpath)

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


(import (srfi 64))

(define args (cdr (command-line)))
(define name (car args))
(define file (cadr args))

(define (report-failure runner)
  (when (memq (test-result-kind runner) '(fail))
    (let ((r (test-result-alist runner)))
      (define (field key) (let ((p (assq key r))) (and p (cdr p))))
      (display (format #f "FAIL ~a:~a : ~s~%     expected : ~s~%     actual   : ~s~%"
		       (field 'source-file) (field 'source-line) (field 'source-form)
		       (field 'expected-value) (field 'actual-value))))))

(define runner (test-runner-null))
(test-runner-on-test-end! runner report-failure)
(test-runner-current runner)
(test-begin name)
;; a converted file is loaded ; a class (the converted file compiled by kawa -C , in the classpath) is run
(if (string=? file "--class")
    (let ((c (java.lang.Class:forName (caddr args))))
      (invoke (invoke c 'newInstance) 'run))
    (load file))
(define passes (test-runner-pass-count runner))
(define fails (test-runner-fail-count runner))
(test-end name)
(display (format #f "~a : ~a checks passed , ~a failed~%" name passes fails))
(exit (min fails 255))
