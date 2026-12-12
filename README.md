# JavaScript Lexer & Parser — ECMAScript 2025 (Phases 1 and 2)

A lexer and parser for the **JavaScript / ECMAScript 2025** language, built with
**ANTLR 4**. It reads a `.js` source file, extracts every lexeme as a typed token with its
exact `line:column` position, reports **lexical errors**, then builds a parse tree and
reports **syntax errors** with readable messages.

> Compilers Project — Phase 1 (lexer: `JavaScriptLexer.g4`, driver `Main.java`) and
> Phase 2 (parser: `JavaScriptParser.g4`, driver `ParserMain.java`).

---

## ✨ Recognized Tokens

| Category | Examples |
|---|---|
| Reserved keywords | `var`, `let`, `if`, `else`, `return`, `function`, … |
| Numbers | `42` (INTEGER), `3.14` (FLOAT), `0xFF` (HEX), `0o17` (OCTAL), `0b101` (BINARY), `10n` (BIGINT), plus legacy octal `0123` and non-octal decimal `0189` |
| Booleans | `true`, `false` |
| String literals | `"..."` and `'...'` with escape sequences and line continuation |
| Template literals | `` `...` `` spanning multiple lines, with nested `${ ... }` (one token) |
| Operators & punctuation | `+  -  *  /  =  ==  ===  <  >  &&  ||  !  ;  ,  {  }  (  )  [  ]` … |
| Identifiers & variables | `myVar`, `_x`, `$count`, … |
| Comments | `// single line`, `/* multi line */` (listed in the token output) |
| Regex literals | `/ab+c/gi` (a `/` is a regex or a division depending on the previous token) |

### Special cases handled (the heart of this phase)

1. **Single-line strings** — start and end with the same quote; may contain the *other*
   quote without escaping; escape sequences `\X` are accepted as-is; **line continuation**
   (backslash + newline) extends the STRING token across two lines as one token:
   `var a='It\'s a"beautiful" day';` and `var b="abc\<newline>def";`
2. **Template literals** — multi-line strings between backticks.
3. **Multi-line comments** — including unterminated detection.
4. **Lexical errors** — unterminated strings/templates/comments, stray characters, and invalid
   numeric literals (`1__2`, `1e+`, `1.5n`, `123abc`, `5x`) are reported as
   `Invalid or unexpected token` with exact position.
5. **Extras beyond the spec sheet** — ES2021 numeric separators (`1_000`), ES2023 hashbang
   (`#!/usr/bin/env node`), legacy octal numbers.

---

## 📤 Output Format

```
--- Tokens Found ---
Text:[var] -> Type:RESERVED_KEYWORD (1:0)
Text:[s] -> Type:IDENTIFIER (1:4)
Text:[=] -> Type:ASSIGN (1:6)
Text:[var] -> Type:RESERVED_KEYWORD (2:0)
...
--- Lexical Errors: 1 ---
Error at 1:8 Invalid or unexpected token (unterminated string literal): "abc\n

--- Syntax Errors: 1 ---
Error at 2:0 Unexpected 'var'
```

Every token prints: **lexeme first**, then its **type**, then its **(line:column)**.
Errors print: `Error at line:column message`. Keywords print as `RESERVED_KEYWORD`
(`CONTEXTUAL_KEYWORD` for `async of get set as from target`, which are also ordinary
identifiers); all other types are the ANTLR token names from `JavaScriptLexer.g4`.

## ▶️ Command line

Two separate programs, one per phase:

```
java Main file.js                     Phase 1: tokens + lexical errors
java ParserMain file.js               Phase 2: parse; prints the parse tree when there are no errors
java ParserMain file.js --no-tree     do not print the tree
java ParserMain file.js --first-error show only the first syntax error (by default every
                                      syntax error is listed; later ones are often follow-on
                                      errors of the first)
```
Exit code is 0 when there are no errors, 1 otherwise. `ParserMain` also reports lexical
errors (briefly) and skips those tokens, so one bad token does not flood the output.

---

## 🌳 Parser notes (Phase 2)

* **One** directly left-recursive `expression` rule; alternatives are ordered from the
  highest to the lowest precedence (member access / call, postfix, unary, `**`,
  `* / %`, `+ -`, shifts, relational, equality, `&`, `^`, `|`, `&&`, `??`, `||`,
  `?:`, assignment). `**`, `?:` and assignment are right-associative (`<assoc=right>`).
* **Automatic Semicolon Insertion**: a statement ends with `;`, a line break, `}` or the
  end of file. Two statements on one line need `;` (`let x = 1 let y = 2` is an error).
  `return`, `break`, `continue`, `throw`, `yield`, `++`/`--` and `=>` honour the
  "no line terminator here" rules. This uses Java semantic predicates (see the
  `@parser::members` block), so the grammar targets Java.
* The comma operator lives in `expressionSequence`; `expression` itself has no comma so
  arguments / array elements / property values can reuse it.
* `async of get set as from target` can be used as variable names.
* Early errors that a context-free grammar cannot express are checked by
  `ParserMain.EarlyErrorChecker` after parsing: invalid assignment targets (`1 = 2`,
  `a + b = c`, `5++`), missing initializers (`const x;`, `let [a];`, `for (const i; ;)`),
  initializers in `for-in` / `for-of` heads (`for (let x = 1 of y)`), and `a ?? b || c` without
  parentheses. Rest parameters / rest properties (`...r`) must be last, with no trailing comma;
  that one is enforced by the grammar itself.
* **Known limitations**: expressions inside `${ ... }` of a template literal are part of
  the template token and are not parsed; `-2 ** 2` is accepted as `(-2) ** 2` (as in the
  assignment's precedence table; real JavaScript rejects it); regex-vs-division after `}`
  is decided as "regex"; no `let`/`yield`/`await` as identifiers, no `#x in obj`.

---

## 📁 Project Layout

```
.
├── JavaScriptLexer.g4        # ANTLR lexer grammar (all rules + special cases)
├── JavaScriptParser.g4       # ANTLR parser grammar (statements, functions, expressions)
├── Main.java                 # Phase 1 driver: token list + lexical errors
├── ParserMain.java           # Phase 2 driver: parser, readable syntax errors, early errors
├── test.js                   # Happy-path test: every token category
├── special.js                # Special-cases test: escapes, continuation, templates
├── error.js                  # Lexical-errors test: unterminated/invalid lexemes
├── README.md
└── .gitignore
```

---

## ⚙️ Setup

**Requirements:** JDK 17+ and the ANTLR 4.13.2 complete jar.

1. Download the jar into the project root:
   <https://www.antlr.org/download/antlr-4.13.2-complete.jar>
2. Generate the lexer and parser from the grammars:
   ```bash
   java -jar antlr-4.13.2-complete.jar JavaScriptLexer.g4
   java -jar antlr-4.13.2-complete.jar JavaScriptParser.g4
   ```
3. Compile the generated classes + driver (use `:` instead of `;` on Linux/macOS):
   ```bash
   javac -cp ".;antlr-4.13.2-complete.jar" JavaScriptLexer.java JavaScriptParser*.java Main.java ParserMain.java
   ```

---

## 🧪 Testing

Run the analyzer on each bundled test file:

```bash
java -cp ".;antlr-4.13.2-complete.jar" Main test.js
java -cp ".;antlr-4.13.2-complete.jar" Main special.js
java -cp ".;antlr-4.13.2-complete.jar" Main error.js
java -cp ".;antlr-4.13.2-complete.jar" ParserMain master_test.js
java -cp ".;antlr-4.13.2-complete.jar" ParserMain invalid_master_test.js
```

| File | What it proves | Expected result |
|---|---|---|
| `test.js` | Every token category lexes correctly (keywords, all number bases, booleans, strings, operators, identifiers, comments) | Full token list, `--- Lexical Errors: 0 ---` |
| `special.js` | Escape sequences, quotes-inside-quotes, **line continuation** (one STRING token spanning two lines), multi-line **template literals**, multi-line comments | Multi-line tokens reported as single tokens with start position; exactly 2 lexical errors, for `123abc` and `5x` |
| `error.js` | Unterminated string, stray characters, invalid numeric literals, unterminated comment | `--- Lexical Errors: N ---` with each error at its exact `line:column` |

---

## 🗺️ Roadmap

- [x] Phase 1 — Lexical analysis
- [x] Phase 2 — Syntax analysis (parser, `JavaScriptParser.g4`)