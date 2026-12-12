// ============================================================
// invalid_lexical_test.js  -  LEXICAL errors (Phase 1).
//
//   java Main invalid_lexical_test.js
//
// Expected: "--- Lexical Errors: 14 ---": one error per case [01]..[13]
// at the line of that case, plus the unterminated comment at the end.
// Valid tokens around each mistake must still be listed normally.
// The unterminated comment must stay LAST: it runs to the end of the file.
// ============================================================

// [01] Unterminated string (double quotes)
//      expect: Invalid or unexpected token (unterminated string literal)
var s = "abc

// [02] Unterminated string (single quotes)
//      expect: Invalid or unexpected token (unterminated string literal)
var t = 'abc

// [03] Malformed hexadecimal literal
//      expect: Invalid or unexpected token (malformed hexadecimal literal)
let h = 0xG;

// [04] Malformed octal literal
//      expect: Invalid or unexpected token (malformed octal literal)
let o = 0o9;

// [05] Malformed binary literal
//      expect: Invalid or unexpected token (malformed binary literal)
let b = 0b2;

// [06] Exponent without digits
//      expect: Invalid or unexpected token (malformed exponent)
let e = 1e+;

// [07] Double numeric separator
//      expect: Invalid or unexpected token (misplaced numeric separator)
let n1 = 1__0;

// [08] Trailing numeric separator
//      expect: Invalid or unexpected token (misplaced numeric separator)
let n2 = 1_;

// [09] BigInt with a fraction
//      expect: Invalid or unexpected token (invalid BigInt literal)
let bi = 1.5n;

// [10] Identifier glued to a number (123abc)
//      expect: Invalid or unexpected token (identifier starts immediately after numeric literal)
let g = 123abc;

// [11] Identifier glued to a number (5x)
//      expect: Invalid or unexpected token (identifier starts immediately after numeric literal)
let f = 5x;

// [12] Illegal character @
//      expect: Invalid or unexpected token (illegal character)
let at = @;

// [13] Illegal character \
//      expect: Invalid or unexpected token (illegal character)
let bs = \;

// [14] Unterminated multi-line comment (must be last)
//      expect: Invalid or unexpected token (unterminated multi-line comment)
let afterwards = 1;
/* this comment is never closed
let swallowed = 2;
