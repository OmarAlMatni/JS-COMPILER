
/* ==========================================
   EXPANDED LEXER TEST
   ========================================== */

// 1. Keywords
let variable = 100;
const PI = 3.14159;
async function example() {
    return await Promise.resolve(true);
}

// 2. Unicode identifiers
let café = 42;
let π = 3.14;
let привет = "hello";

// 3. Numeric separators
let thousand = 1_000_000;
let decimal = 1_234.567_89;
let binary = 0b1010_1010;
let octal = 0o755;
let hexadecimal = 0xDEAD_BEEF;
let big = 123_456n;

// 4. Legacy numbers
let legacyOctal = 077;
let nonOctal = 08;

// 5. String escapes
let newline = "hello\nworld";
let escapedQuote = 'It\'s fine';
let unicode = "\u0041";
let hex = "\x41";
let continuation = "hello\
world";

// 6. Template literals
let template = `hello
world ${variable}`;

// 7. Comments
// single-line comment
/* multiline comment */

// 8. Operators
let a = 1 + 2;
let b = 3 ** 4;
let c = a ?? b;
let d = a?.value;
let e = a && b;
let f = a ||= b;
let g = a >>> b;

// 9. Private identifier
class Example {
    #privateField = 10;
}

// 10. Hashbang-like test (not at file start)
let hashbangTest = "#!not a hashbang";

// 11. Unicode whitespace is not easily visible in this file
// Additional whitespace tests will be separate.
