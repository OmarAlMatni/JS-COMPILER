
lexer grammar JavaScriptLexer;

// ==========================================================================
// JavaScript Lexical Analyzer (ECMAScript-oriented subset)
// Phase 1 - Compilers Project
//
// Expanded version:
// - Unicode-aware identifiers
// - Escaped identifier characters
// - Numeric separators
// - BigInt, binary, octal and hexadecimal literals
// - Legacy numeric forms
// - String escape sequences
// - Unterminated string detection
// - Multiline comments using lexer modes
// - Hashbang comments
// - Expanded keywords and operators
// - Context-sensitive regular-expression literals
// - Template literals with nested ${ ... } interpolation (one token)
// - Lexical error tokens
//
// Line terminators are kept on the HIDDEN channel (not skipped) so that the
// parser can implement Automatic Semicolon Insertion (ASI).
//
// This is NOT a complete ECMAScript 2025 implementation.
// ==========================================================================

@lexer::members {
    // Type of the last token emitted on the default channel. Used to decide
    // whether a '/' starts a regular-expression literal or is a division.
    private int lastSignificantType = -1;

    // For each open '(' : was it the head of if / while / for / with ?
    private final java.util.ArrayDeque<Boolean> parenIsControl = new java.util.ArrayDeque<>();
    // Did the most recent ')' close such a head?   if (x) /re/.test(y)
    private boolean closedControlParen = false;

    @Override
    public Token nextToken() {
        Token t = super.nextToken();
        if (t.getChannel() == Token.DEFAULT_CHANNEL) {
            if (t.getType() == LEFT_PAREN) {
                parenIsControl.push(lastSignificantType == IF || lastSignificantType == WHILE
                        || lastSignificantType == FOR || lastSignificantType == WITH);
            } else if (t.getType() == RIGHT_PAREN) {
                closedControlParen = !parenIsControl.isEmpty() && parenIsControl.pop();
            }
            lastSignificantType = t.getType();
        }
        return t;
    }

    @Override
    public void reset() {
        super.reset();
        lastSignificantType = -1;
        parenIsControl.clear();
        closedControlParen = false;
    }

    // A '/' is a division operator right after a value (identifier, literal,
    // ')' ']' ...). In every other position it starts a regex literal.
    private boolean regexAllowed() {
        switch (lastSignificantType) {
            case IDENTIFIER: case PRIVATE_IDENTIFIER:
            case INTEGER_NUMBER: case FLOAT_NUMBER: case HEX_NUMBER:
            case OCTAL_NUMBER: case BINARY_NUMBER: case LEGACY_OCTAL_NUMBER:
            case NON_OCTAL_DECIMAL: case BIGINT_LITERAL:
            case STRING_LITERAL: case TEMPLATE_LITERAL: case REGEX_LITERAL:
            case BOOLEAN_LITERAL: case NULL: case THIS: case SUPER:
            case GET: case SET: case AS: case FROM: case TARGET:
            case RIGHT_BRACKET:
            case INCREMENT: case DECREMENT:
                return false;
            case RIGHT_PAREN:
                return closedControlParen;
            default:
                return true;
        }
    }
}


// ==========================================================================
// 1. VIRTUAL TOKENS
// ==========================================================================
// These token types are emitted by lexer mode rules using the type() command.
// They do not need to match input text directly in the default mode.

tokens {
    MULTI_LINE_COMMENT,
    UNTERMINATED_COMMENT
}


// ==========================================================================
// 2. HASHBANG COMMENT
// ==========================================================================
// Hashbangs are commonly used in executable JavaScript files.
//
// Example:
// #!/usr/bin/env node
//
// This rule recognizes a hashbang wherever it appears.
// Strict position-at-file-start validation is not implemented yet.

HASHBANG_COMMENT
    : '#!' ~[\r\n\u2028\u2029]* -> channel(HIDDEN)
    ;


// ==========================================================================
// 3. KEYWORDS AND RESERVED WORDS
// ==========================================================================
// Keywords are placed before IDENTIFIER.
// ANTLR resolves equal-length matches using rule order.
//
// Some words here are contextual keywords or future reserved words.
// Treating them as separate tokens is convenient for a lexer assignment,
// but a complete ECMAScript parser must consider their contexts.

BREAK       : 'break';
CASE        : 'case';
CATCH       : 'catch';
CLASS       : 'class';
CONST       : 'const';
CONTINUE    : 'continue';
DEBUGGER    : 'debugger';
DEFAULT     : 'default';
DELETE      : 'delete';
DO          : 'do';
ELSE        : 'else';
EXPORT      : 'export';
EXTENDS     : 'extends';
FINALLY     : 'finally';
FOR         : 'for';
FUNCTION    : 'function';
IF          : 'if';
IMPORT      : 'import';
IN          : 'in';
INSTANCEOF  : 'instanceof';
LET         : 'let';
NEW         : 'new';
RETURN      : 'return';
SUPER       : 'super';
SWITCH      : 'switch';
THIS        : 'this';
THROW       : 'throw';
TRY         : 'try';
TYPEOF      : 'typeof';
VAR         : 'var';
VOID        : 'void';
WHILE       : 'while';
WITH        : 'with';
YIELD       : 'yield';

ENUM        : 'enum';
AWAIT       : 'await';
IMPLEMENTS  : 'implements';
INTERFACE   : 'interface';
PACKAGE     : 'package';
PRIVATE     : 'private';
PROTECTED   : 'protected';
PUBLIC      : 'public';
STATIC      : 'static';

ASYNC       : 'async';
OF          : 'of';
GET         : 'get';
SET         : 'set';
AS          : 'as';
FROM        : 'from';
TARGET      : 'target';

NULL        : 'null';
BOOLEAN_LITERAL
    : 'true'
    | 'false'
    ;


// ==========================================================================
// 4. NUMERIC LITERALS
// ==========================================================================
// JavaScript supports decimal, hexadecimal, binary, octal, floating-point
// and BigInt numeric literals.
//
// Numeric separators (_) are allowed between digits, but not at the
// beginning, end or in consecutive positions.
//
// BigInt literals use the suffix 'n' and cannot contain a decimal point
// or exponent notation.

BIGINT_LITERAL
    : (
          '0' [xX] HEX_DIGIT ( '_'? HEX_DIGIT )*
        | '0' [oO] OCTAL_DIGIT ( '_'? OCTAL_DIGIT )*
        | '0' [bB] BINARY_DIGIT ( '_'? BINARY_DIGIT )*
        | DECIMAL_INTEGER
      ) 'n'
    ;

HEX_NUMBER
    : '0' [xX] HEX_DIGIT ( '_'? HEX_DIGIT )*
    ;

OCTAL_NUMBER
    : '0' [oO] OCTAL_DIGIT ( '_'? OCTAL_DIGIT )*
    ;

BINARY_NUMBER
    : '0' [bB] BINARY_DIGIT ( '_'? BINARY_DIGIT )*
    ;

// Annex B legacy octal representation.
// Examples: 077, 0123
//
// These forms may be restricted in strict mode in actual JavaScript.

LEGACY_OCTAL_NUMBER
    : '0' [0-7]+
    ;

// Annex B legacy non-octal decimal representations.
// Examples: 08, 09, 0129

NON_OCTAL_DECIMAL
    : '0' [89] [0-9]*
    ;

// Floating-point numbers.
//
// Supported examples:
// 3.14
// 3.
// .5
// 3.14e2
// 1e10
// 1_000.50

FLOAT_NUMBER
    : DECIMAL_INTEGER '.' SEP_DIGITS? DECIMAL_EXPONENT?
    | '.' SEP_DIGITS DECIMAL_EXPONENT?
    | DECIMAL_INTEGER DECIMAL_EXPONENT
    ;

// Standard decimal integers.

INTEGER_NUMBER
    : DECIMAL_INTEGER
    ;


// ==========================================================================
// 5. MALFORMED NUMERIC LITERALS
// ==========================================================================
// These rules recognize common invalid numeric forms.
//
// They are deliberately placed after the valid numeric rules.
// ANTLR still selects the longest matching rule.
//
// Examples:
// 0xG
// 0b102
// 0o89
// 1__2
// 1_
// 1e+
// 12.5n

INVALID_HEX_NUMBER
    : '0' [xX] [a-zA-Z0-9_]*
    ;

INVALID_BINARY_NUMBER
    : '0' [bB] [a-zA-Z0-9_]*
    ;

INVALID_OCTAL_NUMBER
    : '0' [oO] [a-zA-Z0-9_]*
    ;

INVALID_NUMERIC_SEPARATOR
    : [0-9]+ '__' [0-9]*
    | [0-9]+ '_'
    | '0' [xXbBoO] '_' [a-zA-Z0-9_]*
    ;

INVALID_EXPONENT
    : [0-9]+ [eE] [+-]?
    | [0-9]+ '.' [0-9]* [eE] [+-]?
    ;

INVALID_BIGINT
    : [0-9]+ '.' [0-9]+ 'n'
    | [0-9]+ [eE] [+-]? [0-9]+ 'n'
    ;

// ECMAScript: the character right after a numeric literal must not be an
// identifier start ("3in", "123abc", "5x"). Placed last among the number
// rules: when a valid number and this rule match the same length (0xFF, 1e5,
// 10n, 1_000) the earlier valid rule wins; it only wins when strictly longer.
INVALID_NUMBER_SUFFIX
    : [0-9] ( '_'? [0-9] )* ( '.' [0-9_]* )? ( [eE] [+-]? [0-9] ( '_'? [0-9] )* )? 'n'? [a-zA-Z_$] [a-zA-Z0-9_$]*
    | '.' [0-9] [0-9_]* ( [eE] [+-]? [0-9] ( '_'? [0-9] )* )? 'n'? [a-zA-Z_$] [a-zA-Z0-9_$]*
    ;



 // ==========================================================================
 // 6. STRING LITERALS
 // ==========================================================================
 // Single-quoted and double-quoted strings use separate character fragments.
 // This allows a string to contain the opposite quote without escaping it.
 //
 // Supported escapes include:
 // - Simple escapes: \n, \t, \r, \b, \f, \v
 // - Escaped quotes and backslashes
 // - Hex escapes: \xFF
 // - Unicode escapes: \uFFFF and \u{1F600}
 // - Escaped line continuations: LF, CR, CRLF, U+2028 and U+2029
 //
 // This is lexical recognition, not complete semantic escape validation.

STRING_LITERAL
    : '\'' SINGLE_STRING_CHARACTER* '\''
    | '"' DOUBLE_STRING_CHARACTER* '"'
    ;

UNTERMINATED_SINGLE_STRING
    : '\'' SINGLE_STRING_CHARACTER* ( '\r'? '\n' | '\u2028' | '\u2029' | EOF )
    ;

UNTERMINATED_DOUBLE_STRING
    : '"' DOUBLE_STRING_CHARACTER* ( '\r'? '\n' | '\u2028' | '\u2029' | EOF )
    ;

// ==========================================================================
// 7. TEMPLATE LITERALS
// ==========================================================================
// Template literals may span multiple lines and contain escaped characters.
//
// Examples:
// `Hello`
// `Hello\nWorld`
// `Value: ${x}`
//
// The entire template is recognized as one token. ${ ... } may contain nested
// braces, strings and nested templates, e.g.  `a ${ `b ${c}` } d`.
// Expressions inside ${...} are NOT separately tokenized or parsed.

TEMPLATE_LITERAL
    : TEMPLATE_BODY
    ;

UNTERMINATED_TEMPLATE
    : '`' TEMPLATE_CHAR* EOF
    ;


// ==========================================================================
// 8. COMMENTS
// ==========================================================================
// Single-line comments consume characters until a line terminator.
//
// Example:
// // comment

SINGLE_LINE_COMMENT
    : '//' ~[\r\n\u2028\u2029]* -> channel(HIDDEN)
    ;

// Multiline comments use a lexer mode.
//
// 'more' preserves the text of the comment while the lexer consumes it.
// When the closing delimiter is found, the complete comment is emitted
// as MULTI_LINE_COMMENT.
//
// If EOF is reached first, UNTERMINATED_COMMENT is emitted instead.

BLOCK_COMMENT_START
    : '/*' -> more, pushMode(COMMENT_MODE)
    ;


// ==========================================================================
// 9. REGULAR-EXPRESSION LITERALS
// ==========================================================================
// '/' is ambiguous: division or the start of a regex. The semantic predicate
// regexAllowed() (see @lexer::members) looks at the previous significant
// token. This rule must come before DIVIDE / DIVIDE_ASSIGN.
//
// NOTE: the old HTML-like comment rules ('<!--' and '-->') were removed: they
// swallowed the rest of the line in valid code such as  while (n --> 0).

REGEX_LITERAL
    : {regexAllowed()}? '/' REGEX_FIRST_CHAR REGEX_CHAR* '/' IdentifierPart*
    ;


// ==========================================================================
// 10. IDENTIFIERS
// ==========================================================================
// Identifiers can begin with Unicode letters, $, _, or Unicode escape
// sequences. Identifier continuation characters include Unicode marks,
// digits, connector punctuation and zero-width joiners.
//
// This is a practical Unicode-aware approximation of ECMAScript's
// IdentifierStart and IdentifierPart rules.
//
// Unicode escapes in identifiers are recognized lexically.
// The lexer does not decode escaped identifiers to compare their values
// against keywords, so escaped keyword spellings require further validation.

PRIVATE_IDENTIFIER
    : '#' IdentifierStart IdentifierPart*
    ;

IDENTIFIER
    : IdentifierStart IdentifierPart*
    ;


// ==========================================================================
// 11. OPERATORS AND PUNCTUATION
// ==========================================================================
// Multi-character operators are placed before single-character operators.
// ANTLR also uses longest-match behavior.
//
// This section covers common ECMAScript operators and punctuation,
// including optional chaining, nullish coalescing and assignment operators.

STRICT_EQUAL
    : '==='
    ;

STRICT_NOT_EQUAL
    : '!=='
    ;

UNSIGNED_RIGHT_ASSIGN
    : '>>>='
    ;

EXPONENT_ASSIGN
    : '**='
    ;

SHIFT_LEFT_ASSIGN
    : '<<='
    ;

SHIFT_RIGHT_ASSIGN
    : '>>='
    ;

AND_ASSIGN
    : '&&='
    ;

OR_ASSIGN
    : '||='
    ;

NULLISH_ASSIGN
    : '??='
    ;

OPTIONAL_CHAIN
    : '?.'
    ;

INCREMENT
    : '++'
    ;

DECREMENT
    : '--'
    ;

EXPONENT
    : '**'
    ;

LEFT_SHIFT
    : '<<'
    ;

RIGHT_SHIFT
    : '>>'
    ;

UNSIGNED_RIGHT_SHIFT
    : '>>>'
    ;

LESS_EQUAL
    : '<='
    ;

GREATER_EQUAL
    : '>='
    ;

EQUAL
    : '=='
    ;

NOT_EQUAL
    : '!='
    ;

LOGICAL_AND
    : '&&'
    ;

LOGICAL_OR
    : '||'
    ;

NULLISH
    : '??'
    ;

PLUS_ASSIGN
    : '+='
    ;

MINUS_ASSIGN
    : '-='
    ;

MULTIPLY_ASSIGN
    : '*='
    ;

DIVIDE_ASSIGN
    : '/='
    ;

MODULO_ASSIGN
    : '%='
    ;

BIT_AND_ASSIGN
    : '&='
    ;

BIT_OR_ASSIGN
    : '|='
    ;

BIT_XOR_ASSIGN
    : '^='
    ;

ARROW
    : '=>'
    ;

ELLIPSIS
    : '...'
    ;

ASSIGN
    : '='
    ;

PLUS
    : '+'
    ;

MINUS
    : '-'
    ;

MULTIPLY
    : '*'
    ;

DIVIDE
    : '/'
    ;

MODULO
    : '%'
    ;

BIT_AND
    : '&'
    ;

BIT_OR
    : '|'
    ;

BIT_XOR
    : '^'
    ;

BIT_NOT
    : '~'
    ;

LOGICAL_NOT
    : '!'
    ;

LESS_THAN
    : '<'
    ;

GREATER_THAN
    : '>'
    ;

QUESTION
    : '?'
    ;

COLON
    : ':'
    ;

SEMICOLON
    : ';'
    ;

COMMA
    : ','
    ;

DOT
    : '.'
    ;

LEFT_PAREN
    : '('
    ;

RIGHT_PAREN
    : ')'
    ;

LEFT_BRACE
    : '{'
    ;

RIGHT_BRACE
    : '}'
    ;

LEFT_BRACKET
    : '['
    ;

RIGHT_BRACKET
    : ']'
    ;


// ==========================================================================
// 12. WHITESPACE AND LINE TERMINATORS
// ==========================================================================
// ECMAScript includes a number of Unicode whitespace characters.
//
// Whitespace is skipped. Line terminators go to the HIDDEN channel so the
// parser can see them (Automatic Semicolon Insertion, restricted productions
// such as 'return <newline> x').

WS
    : [\t\u000B\u000C\u0020\u00A0\uFEFF]+ -> skip
    ;

LINE_TERMINATOR
    : [\r\n\u2028\u2029]+ -> channel(HIDDEN)
    ;


// ==========================================================================
// 13. ERROR CHARACTER
// ==========================================================================
// If no other rule matches, any character becomes ERROR_CHAR.
//
// This prevents the lexer from silently ignoring unknown characters.
// Main.java should inspect this token and report it as a lexical error.

ERROR_CHAR
    : .
    ;


// ==========================================================================
// 14. FRAGMENT RULES
// ==========================================================================
// Fragments are helper rules that are never emitted as independent tokens.
// They are used by other lexer rules.

// Numeric fragments

fragment DECIMAL_INTEGER
    : '0'
    | [1-9] ( '_'? [0-9] )*
    ;

fragment SEP_DIGITS
    : [0-9] ( '_'? [0-9] )*
    ;

fragment DECIMAL_EXPONENT
    : [eE] [+-]? SEP_DIGITS
    ;

fragment HEX_DIGIT
    : [0-9a-fA-F]
    ;

fragment OCTAL_DIGIT
    : [0-7]
    ;

fragment BINARY_DIGIT
    : [01]
    ;

fragment HEX_ESCAPE_DIGIT
    : [0-9a-fA-F]
    ;



 // ==========================================================================
 // STRING FRAGMENTS
 // ==========================================================================

 // Characters allowed inside a single-quoted string.
 // Double quotes are allowed without escaping.

fragment SINGLE_STRING_CHARACTER
    : ~['\\\r\n\u2028\u2029]
    | ESCAPE_SEQUENCE
    | LINE_CONTINUATION
    ;

 // Characters allowed inside a double-quoted string.
 // Single quotes are allowed without escaping.

fragment DOUBLE_STRING_CHARACTER
    : ~["\\\r\n\u2028\u2029]
    | ESCAPE_SEQUENCE
    | LINE_CONTINUATION
    ;

 // Common JavaScript escape sequences.

fragment ESCAPE_SEQUENCE
    : '\\' 'x' HEX_ESCAPE_DIGIT HEX_ESCAPE_DIGIT
    | '\\' 'u' HEX_ESCAPE_DIGIT HEX_ESCAPE_DIGIT HEX_ESCAPE_DIGIT HEX_ESCAPE_DIGIT
    | '\\' 'u' '{' HEX_ESCAPE_DIGIT+ '}'
    | '\\' [0-9]
    // Any other character after a backslash is kept as-is: \n \t \' \" \\ \/ \d \. \-
    // (\x and \u are excluded above so that malformed \xZZ / \u12 stay errors,
    // and line terminators are handled by LINE_CONTINUATION).
    | '\\' ~[xu0-9\r\n\u2028\u2029]
    ;

 // Line continuation: backslash followed by a line terminator.
 // CRLF must be handled as a single pair, not two separate characters.

fragment LINE_CONTINUATION
    : '\\' '\r\n'
    | '\\' [\r\n\u2028\u2029]
    ;

// Regular-expression fragments

fragment REGEX_FIRST_CHAR
    : ~[*\\/\r\n\u2028\u2029[]
    | REGEX_BACKSLASH
    | REGEX_CLASS
    ;

fragment REGEX_CHAR
    : ~[\\/\r\n\u2028\u2029[]
    | REGEX_BACKSLASH
    | REGEX_CLASS
    ;

fragment REGEX_BACKSLASH
    : '\\' ~[\r\n\u2028\u2029]
    ;

fragment REGEX_CLASS
    : '[' ( ~[\]\\\r\n\u2028\u2029] | REGEX_BACKSLASH )* ']'
    ;

// Template-literal fragments (recursive, so ${ `nested ${templates}` } works)

fragment TEMPLATE_BODY
    : '`' TEMPLATE_CHAR* '`'
    ;

fragment TEMPLATE_CHAR
    : '\\' .
    | '$' '{' TEMPLATE_EXPR_PART* '}'
    | '$' {_input.LA(1) != '{'}?
    | ~[`\\$]
    ;

fragment TEMPLATE_EXPR_PART
    : '{' TEMPLATE_EXPR_PART* '}'
    | TEMPLATE_BODY
    | '\'' ( '\\' . | ~['\\\r\n] )* '\''
    | '"' ( '\\' . | ~["\\\r\n] )* '"'
    | ~[{}`'"]
    ;

// Unicode identifier fragments

fragment IdentifierStart
    : [a-zA-Z_$]
    | [\p{L}]
    | [\p{Nl}]
    | UnicodeEscapeSequence
    ;

fragment IdentifierPart
    : IdentifierStart
    | [0-9]
    | [\p{Mn}]
    | [\p{Mc}]
    | [\p{Nd}]
    | [\p{Pc}]
    | '\u200C'
    | '\u200D'
    ;

fragment UnicodeEscapeSequence
    : '\\' 'u' HEX_ESCAPE_DIGIT HEX_ESCAPE_DIGIT HEX_ESCAPE_DIGIT HEX_ESCAPE_DIGIT
    | '\\' 'u' '{' HEX_ESCAPE_DIGIT+ '}'
    ;


// ==========================================================================
// 15. MULTILINE COMMENT MODE
// ==========================================================================
// After BLOCK_COMMENT_START, the lexer switches into COMMENT_MODE.
//
// The 'more' command accumulates comment characters rather than emitting
// separate tokens. The comment is emitted only when it closes or EOF occurs.

mode COMMENT_MODE;

// Closing delimiter: emits the complete comment token and exits the mode.

COMMENT_END
    : '*/' -> type(MULTI_LINE_COMMENT), channel(HIDDEN),popMode
    ;

// Continue accumulating the comment.

COMMENT_CONTENT
    : . -> more
    ;

// EOF without a closing delimiter.

COMMENT_EOF
    : EOF -> type(UNTERMINATED_COMMENT), popMode
    ;
