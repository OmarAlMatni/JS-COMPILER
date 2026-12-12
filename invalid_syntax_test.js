// ============================================================
// invalid_syntax_test.js  -  SYNTAX errors, one mistake per case.
//
//   java ParserMain invalid_syntax_test.js
//
// Every case below must be REJECTED. Above each mistake the comment
// shows the message ParserMain gives for it (the column is counted
// from 0 inside that line). After the first error of a case the parser
// may report a few follow-on errors; that is normal for ANTLR. The
// useful check is: the FIRST error reported on each case's line must
// match the comment. (The ready(); line before each case is valid code
// and only gives every message the same preceding token.) The last
// case (unclosed '{') must stay last, because it runs to the end of the file.
// ============================================================

// [01] Missing expression after =
//      expect: col 8  Unexpected ';' after '=': expected an expression
ready();
let a = ;

// [02] Number where a name is expected
//      expect: col 4  Unexpected '5' after 'let'
ready();
let 5 = 1;

// [03] Missing ')' in if condition
//      expect: col 10  Unexpected '{' after '1'
ready();
if (x > 1 { y(); }

// [04] Missing '(' in while
//      expect: col 6  Missing '(' before 'x'
ready();
while x < 10) { x++; }

// [05] Missing comma between parameters
//      expect: col 15  Unexpected 'b' after 'a'
ready();
function add(a b) { return a; }

// [06] Missing ')' in call
//      expect: col 16  Missing ')' before ';'
ready();
console.log("hi";

// [07] Missing ']' in array literal
//      expect: col 18  Unexpected ';' after '3': expected ',' or ']'
ready();
let arr = [1, 2, 3;

// [08] Missing value in object literal
//      expect: col 19  Unexpected '}' after ':': expected an expression
ready();
let o = { a: 1, b: };

// [09] Missing ternary alternative
//      expect: col 16  Unexpected ';' after ':': expected an expression
ready();
let t = c ? 1 : ;

// [10] Arrow function without parameters
//      expect: col 8  Unexpected '=>' after '=': expected an expression
ready();
let f = => 1;

// [11] Missing ';' in for header
//      expect: col 15  Unexpected 'i' after '0'
ready();
for (let i = 0 i < 3; i++) { }

// [12] case without a value
//      expect: col 17  Unexpected ':' after 'case': expected an expression
ready();
switch (x) { case: break; }

// [13] try without catch/finally
//      expect: col 13  Unexpected ';' after '}': expected 'catch' or 'finally'
ready();
try { f(); } ;

// [14] Anonymous class declaration
//      expect: col 0  Unexpected 'class' after ';'
ready();
class { }

// [15] const without a name
//      expect: col 6  Unexpected '=' after 'const'
ready();
const = 1;

// [16] Empty default in array pattern
//      expect: col 12  Unexpected ']' after '=': expected an expression
ready();
let [a, b = ] = v;

// [17] throw without a value
//      expect: col 5  Unexpected ';' after 'throw': expected an expression
ready();
throw;

// [18] Operator without right operand
//      expect: col 8  Unexpected ';' after '+': expected an expression
ready();
x = 5 + ;

// [19] Two statements on one line, no ';'
//      expect: col 10  Unexpected 'let' after '3' (missing ';' before it?)
ready();
let y = 3 let z = 4;

// [20] Two identifiers in a row
//      expect: col 2  Unexpected 'b' after 'a'
ready();
a b;

// [21] Anonymous function declaration
//      expect: col 0  Unexpected 'function' after ';'
ready();
function () { }

// [22] else without if
//      expect: col 0  Unexpected 'else' after ';': expected an expression
ready();
else { }

// [23] Missing ')' in nested call
//      expect: col 13  Missing ')' before ';'
ready();
foo(1, bar(2);

// [24] Missing ')' in parenthesized expression
//      expect: col 14  Missing ')' before ';'
ready();
let s = (1 + 2;

// [25] do-while without while
//      expect: col 12  Unexpected ';' after '}': expected 'while'
ready();
do { x++; } ;

// [26] Double comma in object literal
//      expect: col 15  Missing '}' before ','
ready();
let d = { a: 1,, b: 2 };

// [27] Missing comma in array literal
//      expect: col 11  Unexpected '2' after '1'
ready();
let q = [1 2 3];

// [28] Missing comma in call arguments
//      expect: col 4  Unexpected '2' after '1'
ready();
f(1 2);

// [29] Method without a body
//      expect: col 14  Unexpected '}' after ')'
ready();
class A { m() }

// [30] async function without a name
//      expect: col 0  Unexpected 'async' after ';'
ready();
async function () { }

// [31] new without a constructor
//      expect: col 11  Unexpected ';' after 'new'
ready();
let n = new;

// [32] Double dot
//      expect: col 4  Unexpected '.' after '.'
ready();
obj..prop;

// [33] Ternary without ':'
//      expect: col 5  Unexpected ';' after 'b'
ready();
a ? b;

// [34] Object rest not last
//      expect: col 12  Missing '}' before ','
ready();
let {a, ...r, b} = o;

// [35] Rest parameter not last
//      expect: col 15  Unexpected ',' after 'r'
ready();
function f(...r, x) { }

// [36] ?? without right operand
//      expect: col 9  Unexpected ';' after '??': expected an expression
ready();
x = a ?? ;

// [37] if with empty branch
//      expect: col 7  Unexpected 'else' after ')': expected an expression
ready();
if (a) else b;

// [38] Missing comma in array pattern
//      expect: col 7  Unexpected 'b' after 'a'
ready();
let [a b] = v;

// [39] Stray closing brace
//      expect: col 7  Unexpected '}' after ';': expected an expression
ready();
x = 1; }

// [40] Stray closing parenthesis
//      expect: col 5  Unexpected ')' after '1'
ready();
x = 1); 

// [41] Empty condition in while
//      expect: col 7  Unexpected ')' after '(': expected an expression
ready();
while () x++;

// [42] Bad for-of
//      expect: col 13  Unexpected ')' after 'of': expected an expression
ready();
for (let x of) x++;

// [43] return value then another value
//      expect: col 24  Unexpected '2' after '1'
ready();
function g() { return 1 2; }

// [44] Missing '}' at end of file (unclosed function)
//      expect: col 0  Unexpected end of file: '{' opened at 234:20 is never closed
ready();
function unclosed() {
