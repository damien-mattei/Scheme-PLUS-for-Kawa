<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for Kawa Scheme<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Kawa is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before Kawa runs or compiles them , and the libraries of Scheme+ must be compiled).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-TR7" target="_blank">TR7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Changes of version 23.0:</u></h2>
<p>With the type annotation , {a ≠ b} of two numbers of known types is written (not (= a b)) , and a variable that
receives (if test a b) is declared with its type when the two values are numbers of the same type : the integers of the
benchmarks (Syracuse , infix) are about 6 times faster (0.26 s instead of 1.55 s). The pragmas LOOPS-OFF and LOOPS-ON of the other versions of
Scheme+ (see <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>)
are accepted , without effect : Kawa keeps the loops of Scheme+ , that the Java virtual machine compiles well. The
benchmarks of Scheme+ are in examples/benchmarks.</p>

<h2><u>Changes of version 22.1:</u></h2>
<p><b>The procedure int of Scheme+ is named integer-part in Kawa</b> (the integer part , an exact integer :
<code>(integer-part 3.7)</code> is 3 , <code>(integer-part -3.7)</code> is -3) : exported under the name int , it hid the
type int of Java in a program that imports (Scheme+) : <code>::int</code> was refused at compile time and
<code>(as int 3)</code> failed at the execution. <code>int</code> is again the type of Java , as without Scheme+ ; a
program that called <code>(int x)</code> must call <code>(integer-part x)</code>. Only Kawa changes : the other
versions of Scheme+ keep int. The test <code>tests/test-int-type+.scm</code> (15 checks).</p>
<p><b>The Java array types and the generic types in the mode of Kawa</b> (KAWA-MODE-ON or --kawa) : a
<code>[ ... ]</code> written right after a datum is read as the reader of Kawa does ,
<code>($bracket-apply$ datum ...)</code> : <code>int[]</code> , <code>String[]</code> , <code>int[][]</code> ,
<code>java.util.List[String]</code> , <code>::int[]</code>. Before , the reader of Scheme+ cut <code>int[]</code> in two.</p>
<p><b>The access of Scheme+ on the Java arrays</b> : <code>{a[i]}</code> , <code>{a[i] &lt;- x}</code> ,
<code>{m[i j]}</code> , the slices <code>{a[i : j]}</code> and their assignment , as on the vectors but without
negative index nor step (Java has none). The tests <code>tests/test-kawa-arrays+.scm</code> (33 checks) and
<code>tests/test-kawa-arrays-sweet+.scm</code> (13 checks) , run as scripts and compiled.</p>
<p><b>The access to a member after an expression</b> , as the reader of Kawa : <code>(point):x</code> is read
<code>($lookup$ (point) (quasiquote x))</code> , in every mode and in both syntaxes (curly infix and sweet-expressions) ,
also in an infix expression (<code>{(point):x + 1}</code>) and repeated (<code>(f a):b:c</code>) ; a method is called
by <code>((point):toString)</code>. Before , the reader of Scheme+ read <code>(point):x</code> as two data ,
<code>(point)</code> and the symbol <code>:x</code>. The test <code>tests/test-kawa-member+.scm</code> (11 checks).</p>

<h2><u>Changes of version 22.0:</u></h2>
<p>The new declaration <code>(declare-literal op ...)</code> tells the parser of Scheme+ to leave <code>op</code> as it
is written in the rest of the file : <code>op</code> is no more an infix operator for it , because it belongs to the
syntax of an other macro (in Scheme+ for Racket , the <code>-&gt;</code> of <code>_fun</code> in its FFI). For example a
macro of the program whose syntax has the literal <code>-&gt;</code> : with <code>(declare-literal -&gt;)</code> ,
<code>(arrow -&gt; 5)</code> and <code>{r &lt;+ (arrow -&gt; 5)}</code> are kept as written , instead of being read
<code>(-&gt; arrow 5)</code>. The declaration concerns the guess of the infix expressions in <code>( )</code> and the
two parsers (Pratt and the old one) , also when the first element of the form is a procedure or a macro of the file ;
<code>{a -&gt; b}</code> stays <code>(-&gt; a b)</code> (the simple rule of SRFI 105) ; it holds only in the file where
it is written. The test <code>tests/test-declare-literal+.scm</code> (33 checks , run as a script and compiled). The version 22.0 is the one of the five versions of
Scheme+ (Racket , Guile , Kawa , CHICKEN , Chez Scheme) , at the same level for <code>declare-literal</code>.</p>

<h2><u>Changes of version 21.1.1:</u></h2>
<p>The readers of SRFI 105 and SRFI 110 read the characters of a port in a fixed order (let* in process-char , the
character read before the rest in read-until-delim of SRFI 105 , and in read-digits , read-symbol-elements and
accumulate-ichar of SRFI 110) : the order of evaluation of the arguments of a call and of the inits of a let is not
specified in Scheme ; the results are the same with Kawa. In the back propagation version 2 , random is written in
Scheme+ and overloaded by the type of its argument (overload-procedure : random-integer for an integer , random-real for
a real) : the type annotation chooses the procedure when it converts the program. The links to the other versions of
Scheme+ (Racket , Guile , CHICKEN , Chez Scheme).</p>

<h2><u>Changes of version 21.1:</u></h2>
<p>A return written in the template of another macro used in the body of def or lambda+ now returns from it , as in
Racket and Guile : it was ignored silently. Kawa has no syntax parameters : def , def-function and lambda+ keep their
local binding of return and also put their continuation in the parameters current-return and current-return-rec
(Scheme+/return.scm) , that the global return and return-rec call ; out of def and lambda+ they raise an error.</p>

<h2><u>Changes of version 21.0:</u></h2>
<p>Scheme+ for Kawa is updated to the level of <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Scheme+ for Guile</a>
version 21.0 , itself at the level of <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Scheme+ for Racket</a>
version 21.0 (the version number is now the one of Guile and Racket ; the support of RacketScript concerns only Racket) : the libraries of Scheme+ and the parser are translated from
the Guile version , with the same features : infix with operator precedence (Pratt parser) , chained comparisons that
evaluate a middle operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def with
return , overloading , type annotation and inference (ANNOTATION-ON) , pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF ,
sweet-expressions (SRFI 110 : the indentation instead of the parenthesis).</p>

<h3>Requirements and build</h3>
<p>Kawa 3.1.1 (developed and tested with Kawa 3.1.1 and OpenJDK 21 under <b>Linux</b>).</p>
<p><b>The libraries of Scheme+ must be compiled</b> (kawa -C) : the macros of Scheme+ read data at expansion time
(the lists of operators , the tables of the Pratt parser ...) , that Kawa gives from compiled libraries , not from their
sources. In the directory of Scheme+ for Kawa :</p>
<pre>
make
</pre>
<p>compiles the libraries in the order of their dependencies , the classes being written next to the sources (about one
minute). <b>make clean</b> removes them.</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4kawa.scm</b> , then run or compiled by Kawa , with
the directory of Scheme+ for Kawa in the classpath (else Kawa compiles again the libraries from their sources) :</p>
<pre>
CLASSPATH=&lt;directory of Scheme+ for Kawa&gt; kawa &lt;directory of Scheme+ for Kawa&gt;/curly-infix2prefix4kawa.scm program+.scm &gt; program.scm
CLASSPATH=&lt;directory of Scheme+ for Kawa&gt; kawa program.scm
</pre>
<p>or , with the variable SCHEME_PLUS_FOR_KAWA set to the directory of Scheme+ for Kawa , the script scheme+2kawa.sh
writes program.scm :</p>
<pre>
scheme+2kawa.sh program+.scm
</pre>
<p>A program begins with <code>(import (Scheme+))</code>. The options of the parser : <b>--kawa</b> (below) ,
<b>--verbose</b> , <b>--help</b>. The comments are not copied into the converted file. The parser gives the same code as the
parser of Racket (curly-infix2prefix4racket.rkt) , checked on the 45 programs of Scheme+ in curly infix of its tests
(43 identical , the 2 others differ by Kawa itself : string-split is a procedure of Kawa , and Kawa reads 1.0+0.0i as
1.0).</p>

<h3>The square brackets</h3>
<p>Kawa gives a meaning of its own to the square brackets : <code>[1 2 3]</code> is a vector , <code>[1 &lt;: 7]</code> a
range. In Scheme+ for Kawa :</p>
<ul>
<li><b>{v[i]}</b> , the square brackets after an expression in curly infix , is the access of Scheme+ (vectors ,
strings , arrays , slices <code>{v[1 : 3]}</code> , overloaded square brackets) : the parser writes
<code>(bracket-apply v i)</code> , and the access of Kawa ($bracket-apply$ , needed by the Java types) is left untouched.
Write the slices with spaces around the colon : <code>a:b</code> is an access to a member in Kawa.</li>
<li><b>[ ... ] alone</b> are parentheses , as in Scheme+ for Racket and for Guile : <code>(let ([x 1]) x)</code>.</li>
<li>With the option <b>--kawa</b> , the square brackets alone have the meaning of Kawa in the whole file
(<code>[1 2 3]</code> is a vector).</li>
<li>The pragmas <b>KAWA-MODE-ON</b> and <b>KAWA-MODE-OFF</b> do it by region : written alone in a list , they act on the
next elements of the list and everything in them , until the end of the list or the opposite pragma ; written at the top
level of the file , on the rest of the file. The default is KAWA-MODE-OFF (KAWA-MODE-ON with --kawa).</li>
<li><b>The Java array types and the generic types need the mode of Kawa</b> : there , a <code>[ ... ]</code> written
right after a datum (no space) is read as the reader of Kawa does , <code>($bracket-apply$ datum ...)</code> :
<code>(int[] 1 2 3)</code> , <code>(define a ::int[] ...)</code> , <code>String[]</code> , <code>int[][]</code> ,
<code>java.util.List[String]</code>. Inside <code>{ }</code> only an empty <code>x[]</code> is a type ,
<code>{v[i]}</code> stays the access of Scheme+. Outside the mode of Kawa , <code>int[]</code> is read
<code>int ()</code>.</li>
<li><b>The access of Scheme+ on the Java arrays</b> (of any type , in every mode) : <code>{a[i]}</code> ,
<code>{a[i] &lt;- x}</code> , <code>{m[i j]}</code> on an array of arrays , the slices <code>{a[i : j]}</code> ,
<code>{a[i :]}</code> , <code>{a[: j]}</code> , <code>{a[:]}</code> (a copy) and their assignment
(<code>{a[i : j] &lt;- b}</code> copies the first j - i elements of b , an array , a vector or a string). No negative
index and no step : Java has none (<code>{a[-1]}</code> gives the error of Java). When Kawa knows the type of the
array (<code>::int[]</code> , or <code>(define a (int[] 1 2 3))</code>) it shows warnings at compile time on these
accesses (« type int[] is incompatible with required type gnu.lists.GVector » , at lines of the libraries of Scheme+
that the program does not use) : the results are right , the warnings can be ignored.</li>
</ul>
<pre>
(define (f)
  KAWA-MODE-ON
  (define v [1 2 3])          ; a vector of Kawa
  KAWA-MODE-OFF
  (let ([x {v[0]}]) x))       ; parentheses , and the access of Scheme+
</pre>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program.</li>
<li><b>The type annotation writes the types of Kawa</b> (below) instead of the operations of racket/flonum and
racket/fixnum.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of (kawa base) and of
(Scheme+).</li>
<li>The overloaded operator gets its original from the current binding of its name , or from a library given by its
name : <code>(overload-operator * (kawa base) multiply-matrix-matrix (matrix? matrix?))</code>.</li>
<li>Kawa gives inexact results where Racket gives exact ones : <code>(sin 0)</code> is 0.0 , <code>(sqrt 16)</code> is
4.0 (but <code>(√ 16)</code> is 4).</li>
<li>No source locations (the converted file is a new file). A datum comment #;(...) at the top level of a file is
removed by the parser.</li>
</ul>

<h3>The type annotation</h3>
<p>With <b>ANNOTATION-ON</b> the parser infers the types and resolves the overloads , the square brackets and the
assignments of vectors , as in Racket (the same annotation : the parser gives the code of Racket , checked on the 27
annotated programs of its tests , 20 in curly infix and 7 in sweet-expressions). Kawa has no fl+ nor fx+ : a final pass (SRFI-105/kawa-types.scm) writes the types
of Kawa instead :</p>
<ul>
<li>the variables whose type is shown by the typed operations are declared where they are bound (parameters , let , do ,
&lt;+ , the result of a procedure) : flonum? , ℝ , ℝ⁺ give <code>::&lt;double&gt;</code> , fixnum? , ℕ , ℤ , ℕ* , ℤ* give
<code>::&lt;long&gt;</code> , vector? gives <code>::&lt;vector&gt;</code> ; Kawa then compiles the arithmetic into the
primitive operations of the JVM. A variable of numbers that receives a value of a type not known (the result of a call
...) is not declared : a declaration would convert it silently.</li>
<li><b>(type int i)</b> asks <code>::&lt;int&gt;</code> for the variable i of the procedure : the loops on an int are much
faster (the product of matrices of the benchmarks : 262 ms with int indexes , 4548 ms with long ones) , but an int has
32 bits and overflows silently : only on request ,
never by default (an index of a vector is a good use).</li>
<li>A long inner loop runs faster in a procedure of its own , with its sum declared (<code>{sum &lt;+ 0.0}</code> before the
loop for) : the Java virtual machine compiles a procedure called often , but it
can not always compile a loop while it runs , and then interprets it. The product of matrices 200x200 of the benchmarks ,
20 times : 36.5 s with three nested loops in one procedure , 1.0 s with the inner loop in its own procedure , without
(type int i).</li>
<li>flexp , flsqrt ... are written java.lang.Math:exp ... ; the operations of a flonum and a fixnum stay the macros of
Scheme+ (the result of the generic operation : {x * 0} is the exact 0).</li>
<li>A typed value that leaves the typed code (an argument of a procedure , an element of a list , the result of a
procedure not typed) is made again a number of Kawa (double-&gt;flonum , long-&gt;integer of Scheme+) : a
java.lang.Double is not equal? to the flonums of Kawa.</li>
</ul>
<p>The loops for , while and do ... while of Scheme+ are not translated into loops with arguments , as the annotation does
in the other versions of Scheme+ : the Java virtual machine compiles them better with their assigned variables. The
pragmas LOOPS-OFF and LOOPS-ON of these versions are accepted , without effect.</p>
<p>The benchmarks of Scheme+ (<a href="examples/benchmarks">examples/benchmarks</a> , translated from Scheme+ for Racket ,
<b>examples/benchmarks/run-benchmarks.sh</b>) , in ms (the median of 3 elapsed times , on the performance cores of the
processor) , compiled (kawa -C) , Kawa 3.1.1 , OpenJDK 21 :</p>
<pre>
                                  Scheme   not annotated            annotated
                                           prefix    infix          prefix    infix
floats (20 000 000)                 7965      8736     1741           1310      100
product of matrices (200x200 , 20)  7611      7229    19627           1059     1124
integers (Syracuse , 1 000 000)     4144      4274     4192            827      258
trapezoids (20 000 000)             3642      3687     2100            587       16
</pre>

<h3>Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for Kawa : SRFI-110/kernel.scm) , with the curly infix and all of Scheme+ , the type annotation included. It
is converted by the parser sweet-infix2prefix4kawa.scm , with the same options (--kawa , --verbose , --help) :</p>
<pre>
CLASSPATH=&lt;directory of Scheme+ for Kawa&gt; kawa &lt;directory of Scheme+ for Kawa&gt;/sweet-infix2prefix4kawa.scm program-sweet+.scm &gt; program.scm
</pre>
<p>Example (examples/example-sweet+.scm) :</p>

<pre>
import (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(import (Scheme+)) (define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code>. An
empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the read of Kawa. The rules of
Kawa of the curly infix parser hold too (keywords name: , symbols between bars , #!optional , v[i]). The square
brackets alone have the meaning of Kawa with --kawa , or after KAWA-MODE-ON written at the top level of the file (not
by region inside a list as in curly infix) ; there an empty <code>x[]</code> is the Java array type
(<code>int[](1 2 3)</code>) , and a type after :: is written with a space , <code>:: int[]</code> (the reader of Kawa
splits <code>::int</code> , an error is shown for <code>::int[]</code>) ; the access to a member after an expression
is read as in curly infix (<code>(point):x</code> , <code>point():x</code>). The parser gives the same code as the one of SRFI 110 for Racket , checked
on its 9 programs (and the 7 annotated ones , with the annotation). The Makefile of examples/ converts the files named
*-sweet+.scm with this parser , the other ones with curly-infix2prefix4kawa.scm.</p>
<p>The procedure or of Scheme+ is named || in both syntaxes : the reader of SRFI 105 reads || as the symbol of the two
characters || , the reader of SRFI 110 (as in Racket) as the empty symbol ; (Scheme+) defines both names.</p>

<h3>Rules of Kawa</h3>
<ul>
<li><b>A program imports (Scheme+) , not (kawa base)</b> : Kawa refuses a name imported twice , and a program already
has the names of (kawa base). <b>A library</b> imports (kawa base) without the names that (Scheme+) has too :
<pre>
(define-library (my-library)
  (import (except (kawa base) ! define do if when unless)
          (Scheme+))
  ...)
</pre></li>
<li><b>In a program , an overload of an operator holds for the whole file</b> : write <code>(overload-operator + ...)</code>
before any use of +.</li>
<li>A name that ends with a colon is a keyword of Kawa (<code>nbiter: 5000</code>) , except the operators =: and +: of
Scheme+. A colon inside a name is an access to a member of Kawa (<code>r1:apprentissage</code>) , and so is a colon
written right after an expression : <code>(point):x</code> , <code>((point):toString)</code> , <code>"abc":length</code>.</li>
<li>The procedure int of Scheme+ for Racket (the integer part) is named <code>integer-part</code> in Kawa :
<code>int</code> is the type int of Java (<code>::int</code> , <code>(as int x)</code>).</li>
<li>Do not name a procedure *init* : Kawa takes it for the constructor of a class (&lt;init&gt; in Java).</li>
<li>In Kawa , set! of a name never defined at the top level defines it (no error).</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> (or tests/run-tests.sh) converts and runs the tests of Scheme+ for Guile , translated for Kawa ,
written with SRFI 64 ; <b>make test-compiled</b> (tests/run-tests.sh --compiled) compiles each converted test and runs
its class ; the files *-sweet+.scm are converted by sweet-infix2prefix4kawa.scm. 861 checks : 848 pass , the 13 others
are known differences of Kawa with Racket : 3 inexact results of Kawa , 1 set! that defines a name , 2 complex numbers of
the generic log and sqrt of Kawa for -0.0 and +nan.0 (Racket and the annotated code give real numbers) , 7 divisions
by the exact 0 that give +inf.0 in Kawa (an error in Racket).</p>
<p>Then the test suite of the sweet-expression reader of the <a href="https://sourceforge.net/p/readable/code"
target="_blank">Readable project</a> (tests/run-sweet-testsuite.scm , 456 tests) : in the strict SRFI 105 mode 455
pass , and 1 is a known difference of the read of Kawa that reads the expected result (it reads the symbol \\ as \ ,
an escape) ; in the mode of Scheme+ the same 7 tests as in Guile differ (the curly brackets are infix with precedence).
The expected results are read with the name of Kawa of the square brackets (bracket-apply).</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a> ,
the libraries of Scheme+ compiled in the parent directory ; the rules shared by the Makefiles of the examples are in
<a href="examples/common.mk">common.mk</a>). In each directory of examples the converted files are in
output_files_directory/ , the classes of the libraries in libraries_classes_directory/ and the classes of the programs
in classes_files_directory/ : a program run as a script or in the REPL is given only the classes of the libraries (the
classes of the same program , already compiled , would be loaded in place of its source).</p>
<ul>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program in sweet-expressions (prime
numbers , Fibonacci , product of matrices , Newton , if then else , factorial , Collatz , a symbolic adder) , with the
type annotation , <b>make sweet</b>.</li>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b>.</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b>.</li>
<li>The neural network with N hidden layers and its back propagation , in two versions , each one in its directory
with its library of matrices and its Makefile (<b>make</b> in examples/ builds them too) :
<ul>
<li><a href="examples/retropropagation-v2">retropropagation-v2/</a> :
<a href="examples/retropropagation-v2/exo_retropropagationNhidden_layers_matrix_v2_by_vectors4kawa%2B.scm">exo_retropropagationNhidden_layers_matrix_v2_by_vectors4kawa+.scm</a>
, translated from Scheme+ for Guile , with the library <a href="examples/retropropagation-v2/matrix%2B.scm">(matrix+)</a>
(a record type , * overloaded for the matrices) ;</li>
<li><a href="examples/retropropagation-v3">retropropagation-v3/</a> :
<a href="examples/retropropagation-v3/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa+.scm</a>
, translated from Scheme+ for Racket , with the library
<a href="examples/retropropagation-v3/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and · overloaded for the
matrices , the square brackets of the matrices overloaded in the library) : the network is a class of Kawa
(define-simple-class) , built by a procedure with keywords
(<code>(make-ReseauRetroPropagation nc: #(1 2 1) nbiter: 5000 ...)</code>) , random has a fixed seed.</li>
</ul>
In the directory of the version : <b>make retro</b> runs the compiled program , <b>make retro-script</b> runs it as a
script (Kawa compiles the converted source in memory) , <b>make retro-repl</b> starts the REPL of Kawa and displays the
command that loads the program :
<pre>
cd examples/retropropagation-v3
make retro
</pre>
The compiled program can also be run by hand , with kawa or with java : the CLASSPATH gives the libraries of Scheme+
(../..) , the library of matrices (libraries_classes_directory) and the class of the program
(classes_files_directory) , then comes the name of the class (the name of the file without .scm) ; java needs also
kawa.jar , the run time of Kawa (in the directory lib/ of the installation of Kawa , /usr/local/share/kawa/lib by
default) :
<pre>
cd examples/retropropagation-v3
CLASSPATH=../..:libraries_classes_directory:classes_files_directory kawa exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa+
java -cp /usr/local/share/kawa/lib/kawa.jar:../..:libraries_classes_directory:classes_files_directory exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa+
</pre>
With the type annotation (ANNOTATION-ON in their sources) , compiled : the first version takes 1 min 14 s (NOT 0.1 s ,
XOR 2.9 s , SINE 71 s) , the second 1 min 12 s (NOT 0.1 s , XOR 3.2 s , SINE 69 s) ; without it , more than one
hour. In both libraries of matrices the type of the elements is declared ((type ℝ {v1[][]} {v2[][]}) , and the sum
of the product starts at 0.0) : the product is then typed , else each * would go through the overload of * , that
holds for the whole library in Kawa. In the class of the second version the types of the fields are written
again in each method : a class of Kawa has only fields and methods , and the annotation needs them to resolve the
square brackets , + and · of the matrices and vectors.</li>
</ul>

<h2><u>Previous versions:</u></h2>
  <b>Changes of version 9.8:</b> Parser accept nested commented expression with #;<br>
  <br>
  <b>Changes of version 9.7:</b> now Scheme+ can be compiled in java/jakarta classes. Support for Jakarta.
  Fixes Kawa "bug" about syntax transformers not importing definitions at early phase in macro expansion (use <a
  href="https://www.gnu.org/software/kawa/Definitions.html#idm45230723208176">define-early-constant</a> in code).
  <br>
  <br>
  </body>
