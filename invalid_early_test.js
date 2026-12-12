// ============================================================
// invalid_early_test.js  -  errors a context-free grammar cannot express.
//
//   java ParserMain invalid_early_test.js
//
// These are found AFTER a successful parse, so they only show up when the
// file has no syntax errors at all (that is why they are in their own file).
// Expected: exactly 16 errors, in file order, one per case [01]..[16], and
// NOTHING reported for the "must be accepted" block at the end.
// ============================================================

// [01] Assignment to a literal
//      expect: Invalid left-hand side in assignment
1 = 2;

// [02] Assignment to a binary expression
//      expect: Invalid left-hand side in assignment
a + b = c;

// [03] Assignment to a call (engines only fail at run time; rejected here)
//      expect: Invalid left-hand side in assignment
f() = 1;

// [04] Assignment to an optional chain
//      expect: Invalid left-hand side in assignment
a?.b = 1;

// [05] Postfix ++ on a literal
//      expect: Invalid left-hand side expression in postfix operation
5++;

// [06] Prefix ++ on a literal
//      expect: Invalid left-hand side expression in prefix operation
++5;

// [07] ++ on an expression
//      expect: Invalid left-hand side expression in postfix operation
(a + b)++;

// [08] const without initializer
//      expect: Missing initializer in const declaration
const x;

// [09] Array pattern without initializer
//      expect: Missing initializer in destructuring declaration
let [p];

// [10] Object pattern without initializer
//      expect: Missing initializer in destructuring declaration
var {q};

// [11] const without initializer in a for loop
//      expect: Missing initializer in const declaration
for (const i; i < 1; ) { }

// [12] Initializer in for-of
//      expect: for-of loop variable declaration may not have an initializer
for (let k = 1 of []) { }

// [13] Initializer in for-in (let)
//      expect: for-in loop variable declaration may not have an initializer
for (let k = 1 in {}) { }

// [14] ?? mixed with ||
//      expect: Cannot mix '??' with '||' or '&&' without parentheses
x = a ?? b || c;

// [15] || mixed with ??
//      expect: Cannot mix '??' with '||' or '&&' without parentheses
x = a || b ?? c;

// [16] && mixed with ??
//      expect: Cannot mix '??' with '||' or '&&' without parentheses
x = a && b ?? c;

// ------------------------------------------------------------
// MUST BE ACCEPTED: similar-looking code that is valid. No error
// may be reported for any line below.
// ------------------------------------------------------------
a.b = 1; a[0] += 2; (a).b = 3; a.b.c++; --a[0];
[x, y] = [y, x];
({ x, y } = point);
x = (a ?? b) || c;
x = a ?? (b || c);
for (var legacy = 0 in {}) { }
for (const k of []) { }
for (const k in {}) { }
for (let i = 0; i < 1; i++) { }
const ok1 = 1; let [ok2] = []; var { ok3 } = {};
