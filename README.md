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
          style="color: #999999;"> <font size="+2">version 20.6 for Kawa Scheme<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Kawa is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://docs.racket-lang.org/Scheme-PLUS-for-Racket/index.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before Kawa runs or compiles them , and the libraries of Scheme+ must be compiled).</p>

    <h2><u>Changes of version 20.6:</u></h2>
<p>Scheme+ for Kawa is updated to the level of <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Scheme+ for Guile</a>
version 20.6 , itself at the level of <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Scheme+ for Racket</a>
(the version number is now the one of Guile and Racket) : the libraries of Scheme+ and the parser are translated from
the Guile version , with the same features : infix with operator precedence (Pratt parser) , chained comparisons that
evaluate a middle operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def with
return , overloading , pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF. The type annotation (ANNOTATION-ON) is not yet
available in Kawa.</p>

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
<li><b>No type annotation yet</b> : a file with ANNOTATION-ON is converted without it (a warning on stderr) , the
declarations of types are removed. The overloads and the square brackets are then resolved at run time.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of (kawa base) and of
(Scheme+).</li>
<li>The overloaded operator gets its original from the current binding of its name , or from a library given by its
name : <code>(overload-operator * (kawa base) multiply-matrix-matrix (matrix? matrix?))</code>.</li>
<li>Kawa gives inexact results where Racket gives exact ones : <code>(sin 0)</code> is 0.0 , <code>(sqrt 16)</code> is
4.0 (but <code>(√ 16)</code> is 4).</li>
<li>No source locations (the converted file is a new file). A datum comment #;(...) at the top level of a file is
removed by the parser.</li>
</ul>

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
Scheme+. A colon inside a name is an access to a member of Kawa (<code>r1:apprentissage</code>).</li>
<li>(Scheme+) exports <code>int</code> : write the Java type int <code>::&lt;int&gt;</code>.</li>
<li>Do not name a procedure *init* : Kawa takes it for the constructor of a class (&lt;init&gt; in Java).</li>
<li>In Kawa , set! of a name never defined at the top level defines it (no error).</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> (or tests/run-tests.sh) converts and runs the tests of Scheme+ for Guile , translated for Kawa ,
written with SRFI 64 ; <b>make test-compiled</b> (tests/run-tests.sh --compiled) compiles each converted test and runs
its class. 686 checks : 674 pass , the 12 others are known differences of Kawa (3 inexact results of Kawa , 1 set! that
defines a name) or need the type annotation (8).</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a> ,
the libraries of Scheme+ compiled in the parent directory) :</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b>.</li>
<li>The neural network with N hidden layers and its back propagation , in two versions :
<ul>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v2_by_vectors4kawa%2B.scm">exo_retropropagationNhidden_layers_matrix_v2_by_vectors4kawa+.scm</a>
, translated from Scheme+ for Guile , with the library <a href="examples/matrix%2B.scm">(matrix+)</a> (a record type , *
overloaded for the matrices) , <b>make retro</b> ;</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4kawa+.scm</a>
, translated from Scheme+ for Racket , with the library <a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a>
(* and · overloaded for the matrices , the square brackets of the matrices overloaded in the library) : the network is a
class of Kawa (define-simple-class) , built by a procedure with keywords
(<code>(make-ReseauRetroPropagation nc: #(1 2 1) nbiter: 5000 ...)</code>) , random has a fixed seed , <b>make retro-v3</b>.</li>
</ul>
Without the type annotation , NOT and XOR take a few minutes , SINE more than one hour.</li>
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
