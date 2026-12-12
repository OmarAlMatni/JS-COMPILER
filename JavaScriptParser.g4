
parser grammar JavaScriptParser;

options {
    tokenVocab = JavaScriptLexer;
}

// ============================================================
// Java helpers used by semantic predicates.
//
// Automatic Semicolon Insertion (ASI) needs to know whether a line
// terminator separates two tokens. The lexer puts line terminators on the
// HIDDEN channel, so the parser can look at the hidden tokens to the left of
// the next token.
// ============================================================
@parser::members {
    /** True if a line terminator (or a multi-line comment) lies between the previous token and the next one. */
    private boolean lineTerminatorAhead() {
        Token next = _input.LT(1);
        if (next == null || !(_input instanceof BufferedTokenStream)) {
            return false;
        }
        java.util.List<Token> hidden =
            ((BufferedTokenStream) _input).getHiddenTokensToLeft(next.getTokenIndex());
        if (hidden == null) {
            return false;
        }
        for (Token t : hidden) {
            if (t.getType() == JavaScriptLexer.LINE_TERMINATOR) {
                return true;
            }
            if (t.getType() == JavaScriptLexer.MULTI_LINE_COMMENT) {
                String s = t.getText();
                if (s.indexOf('\n') >= 0 || s.indexOf('\r') >= 0
                        || s.indexOf('\u2028') >= 0 || s.indexOf('\u2029') >= 0) {
                    return true;
                }
            }
        }
        return false;
    }

    private boolean noLineTerminatorAhead() {
        return !lineTerminatorAhead();
    }

    private boolean closeBraceAhead() {
        return _input.LT(1).getType() == RIGHT_BRACE;
    }

    /** An expression statement may not start with '{', 'function', 'class' or 'async function'. */
    private boolean expressionStatementAllowed() {
        int t = _input.LT(1).getType();
        if (t == LEFT_BRACE || t == FUNCTION || t == CLASS) {
            return false;
        }
        if (t == ASYNC && _input.LT(2).getType() == FUNCTION) {
            return false;
        }
        return true;
    }
}

// ============================================================
// 1. PROGRAM STRUCTURE
// ============================================================

program
    : (importDeclaration | exportDeclaration | statement)* EOF
    ;

statement
    : blockStatement
    | variableStatement
    | emptyStatement
    | functionDeclaration
    | classDeclaration
    | ifStatement
    | iterationStatement
    | switchStatement
    | returnStatement
    | breakStatement
    | continueStatement
    | throwStatement
    | tryStatement
    | debuggerStatement
    | withStatement
    | labeledStatement
    | expressionStatement
    ;

blockStatement
    : LEFT_BRACE statement* RIGHT_BRACE
    ;

emptyStatement
    : SEMICOLON
    ;

expressionStatement
    : {expressionStatementAllowed()}? expressionSequence eos
    ;

debuggerStatement
    : DEBUGGER eos
    ;

labeledStatement
    : identifier COLON statement
    ;

// End Of Statement (Automatic Semicolon Insertion).
// A statement ends with ';', or - when the semicolon is omitted - at a line
// break, before '}', or at the end of the file. Two statements on the same
// line must be separated by ';'.
eos
    : SEMICOLON
    | EOF
    | {lineTerminatorAhead()}?
    | {closeBraceAhead()}?
    ;

// ============================================================
// 2. VARIABLE DECLARATIONS AND BINDING PATTERNS
// ============================================================

variableStatement
    : variableDeclaration eos
    ;

variableDeclaration
    : variableKind variableDeclaratorList
    ;

variableKind
    : VAR
    | LET
    | CONST
    ;

variableDeclaratorList
    : variableDeclarator (COMMA variableDeclarator)*
    ;

variableDeclarator
    : bindingPattern (ASSIGN expression)?
    ;

bindingPattern
    : bindingIdentifier
    | arrayBindingPattern
    | objectBindingPattern
    ;

// Contextual keywords (async, of, get, set, as, from, target) are ordinary
// identifiers outside their special positions: `let set = new Set();`
bindingIdentifier
    : identifier
    ;

identifier
    : IDENTIFIER
    | ASYNC
    | OF
    | GET
    | SET
    | AS
    | FROM
    | TARGET
    ;

bindingElement
    : bindingPattern (ASSIGN expression)?
    ;

arrayBindingPattern
    : LEFT_BRACKET
      (COMMA | bindingElement COMMA)*
      (ELLIPSIS bindingPattern | bindingElement)?
      RIGHT_BRACKET
    ;

objectBindingPattern
    : LEFT_BRACE RIGHT_BRACE
    | LEFT_BRACE bindingRestProperty RIGHT_BRACE
    | LEFT_BRACE bindingProperty (COMMA bindingProperty)*
      (COMMA bindingRestProperty | COMMA)? RIGHT_BRACE
    ;

bindingProperty
    : propertyName COLON bindingElement
    | bindingIdentifier (ASSIGN expression)?
    ;

// {...rest}: must be the LAST property, no trailing comma after it, and only an identifier.
bindingRestProperty
    : ELLIPSIS bindingIdentifier
    ;


// ============================================================
// 3. CONDITIONAL STATEMENTS
// ============================================================

ifStatement
    : IF LEFT_PAREN expressionSequence RIGHT_PAREN statement
      (ELSE statement)?
    ;

// ============================================================
// 4. LOOPS
// ============================================================

iterationStatement
    : WHILE LEFT_PAREN expressionSequence RIGHT_PAREN statement
    | DO statement WHILE LEFT_PAREN expressionSequence RIGHT_PAREN SEMICOLON?
    | FOR AWAIT LEFT_PAREN forAwaitOfControl RIGHT_PAREN statement
    | FOR LEFT_PAREN forControl RIGHT_PAREN statement
    ;

forAwaitOfControl
    : variableDeclaration OF expression
    | expression OF expression
    ;

forControl
    : variableDeclaration IN expressionSequence
    | variableDeclaration OF expression
    | expression IN expressionSequence
    | expression OF expression
    | expressionSequence? SEMICOLON expressionSequence? SEMICOLON expressionSequence?
    | variableDeclaration SEMICOLON expressionSequence? SEMICOLON expressionSequence?
    ;

// ============================================================
// 5. SWITCH STATEMENT
// ============================================================

switchStatement
    : SWITCH LEFT_PAREN expressionSequence RIGHT_PAREN
      LEFT_BRACE switchClause* RIGHT_BRACE
    ;

switchClause
    : CASE expressionSequence COLON statement*
    | DEFAULT COLON statement*
    ;

// ============================================================
// 6. FUNCTIONS
// ============================================================

functionDeclaration
    : ASYNC? FUNCTION MULTIPLY? bindingIdentifier
      LEFT_PAREN formalParameterList? RIGHT_PAREN
      blockStatement
    ;

functionExpression
    : ASYNC? FUNCTION MULTIPLY? bindingIdentifier?
      LEFT_PAREN formalParameterList? RIGHT_PAREN
      blockStatement
    ;

formalParameterList
    : formalParameter (COMMA formalParameter)* (COMMA restParameter | COMMA)?
    | restParameter
    ;

formalParameter
    : bindingPattern (ASSIGN expression)?
    ;

// function f(a, ...rest)  -  must be last, no trailing comma, no default value.
// (The rest parameter may itself be a pattern: function f(...[x, y]) {} is valid.)
restParameter
    : ELLIPSIS bindingPattern
    ;

// Restricted productions: no line terminator between the keyword and its operand.

returnStatement
    : RETURN ({noLineTerminatorAhead()}? expressionSequence)? eos
    ;

breakStatement
    : BREAK ({noLineTerminatorAhead()}? bindingIdentifier)? eos
    ;

continueStatement
    : CONTINUE ({noLineTerminatorAhead()}? bindingIdentifier)? eos
    ;

throwStatement
    : THROW {noLineTerminatorAhead()}? expressionSequence eos
    ;

// ============================================================
// 7. ARROW FUNCTIONS
// ============================================================

arrowFunction
    : ASYNC? arrowParameters {noLineTerminatorAhead()}? ARROW arrowBody
    ;

arrowParameters
    : bindingIdentifier
    | LEFT_PAREN formalParameterList? RIGHT_PAREN
    ;

// blockStatement is listed FIRST so that `() => {}` and `x => { a }` have a
// block body (as in JavaScript), not an object-literal body. Use `x => ({})`
// to return an object.
arrowBody
    : blockStatement
    | expression
    ;

// ============================================================
// 8. EXCEPTION HANDLING
// ============================================================

tryStatement
    : TRY blockStatement (catchClause finallyClause? | finallyClause)
    ;

catchClause
    : CATCH (LEFT_PAREN bindingPattern RIGHT_PAREN)? blockStatement
    ;

finallyClause
    : FINALLY blockStatement
    ;

// ============================================================
// 9. OTHER STATEMENTS
// ============================================================

withStatement
    : WITH LEFT_PAREN expressionSequence RIGHT_PAREN statement
    ;

// ============================================================
// 10. CLASSES
// ============================================================

classDeclaration
    : CLASS bindingIdentifier (EXTENDS expression)?
      classBody
    ;

classExpression
    : CLASS bindingIdentifier? (EXTENDS expression)?
      classBody
    ;

classBody
    : LEFT_BRACE classElement* RIGHT_BRACE
    ;

classElement
    : SEMICOLON
    | STATIC blockStatement                 // static initialization block
    | STATIC? methodDefinition
    | STATIC? fieldDefinition
    ;

methodDefinition
    : (GET | SET) classElementName
      LEFT_PAREN formalParameterList? RIGHT_PAREN blockStatement
    | ASYNC? MULTIPLY? classElementName
      LEFT_PAREN formalParameterList? RIGHT_PAREN blockStatement
    ;

fieldDefinition
    : classElementName (ASSIGN expression)? eos
    ;

classElementName
    : propertyName
    | PRIVATE_IDENTIFIER
    ;

// ============================================================
// 11. MODULES
// ============================================================

importDeclaration
    : IMPORT importClause FROM STRING_LITERAL eos
    | IMPORT STRING_LITERAL eos
    ;

importClause
    : identifier (COMMA (namespaceImport | namedImports))?
    | namespaceImport
    | namedImports
    ;

namespaceImport
    : MULTIPLY AS identifier
    ;

namedImports
    : LEFT_BRACE (importSpecifier (COMMA importSpecifier)* COMMA?)? RIGHT_BRACE
    ;

importSpecifier
    : identifierName (AS identifier)?
    ;

exportDeclaration
    : EXPORT MULTIPLY (AS identifierName)? FROM STRING_LITERAL eos
    | EXPORT namedExports (FROM STRING_LITERAL)? eos
    | EXPORT DEFAULT functionExpression
    | EXPORT DEFAULT classExpression
    | EXPORT DEFAULT expression eos
    | EXPORT variableStatement
    | EXPORT functionDeclaration
    | EXPORT classDeclaration
    ;

namedExports
    : LEFT_BRACE (exportSpecifier (COMMA exportSpecifier)* COMMA?)? RIGHT_BRACE
    ;

exportSpecifier
    : identifierName (AS identifierName)?
    ;

// ============================================================
// 12. EXPRESSIONS
//
// IMPORTANT:
// All operators are handled by ONE directly left-recursive
// expression rule.
//
// Recursive alternatives are ordered from HIGHER precedence
// to LOWER precedence.
//
// <assoc=right> is used for right-associative operations.
//
// `expression` does NOT contain the comma operator (so that arguments,
// array elements and property values can use it). The comma operator lives
// in expressionSequence, used where JavaScript allows a full Expression.
// ============================================================

expressionSequence
    : expression (COMMA expression)*
    ;

expression

    // --------------------------------------------------------
    // LEVEL 1: PRIMARY EXPRESSIONS AND MEMBER ACCESS
    // Highest precedence.
    // --------------------------------------------------------

    : primaryExpression

    // Function calls.
    | expression arguments

    // Dot member access: object.property / object.#private
    | expression DOT identifierName
    | expression DOT PRIVATE_IDENTIFIER

    // Computed member access: object[index]
    | expression LEFT_BRACKET expressionSequence RIGHT_BRACKET

    // Optional chaining.
    | expression OPTIONAL_CHAIN identifierName
    | expression OPTIONAL_CHAIN LEFT_BRACKET expressionSequence RIGHT_BRACKET
    | expression OPTIONAL_CHAIN arguments

    // Tagged template: tag`text ${x}`
    | expression templateLiteral

    // --------------------------------------------------------
    // LEVEL 2: POSTFIX OPERATORS
    // No line terminator allowed before ++ / --.
    // --------------------------------------------------------

    | expression {noLineTerminatorAhead()}? INCREMENT
    | expression {noLineTerminatorAhead()}? DECREMENT

    // --------------------------------------------------------
    // LEVEL 3: PREFIX / UNARY OPERATORS
    // --------------------------------------------------------

    | INCREMENT expression
    | DECREMENT expression
    | DELETE expression
    | VOID expression
    | TYPEOF expression
    | PLUS expression
    | MINUS expression
    | LOGICAL_NOT expression
    | BIT_NOT expression
    | AWAIT expression

    // --------------------------------------------------------
    // LEVEL 4: EXPONENTIATION
    // Right-associative.
    // Example: 2 ** 3 ** 2 = 2 ** (3 ** 2)
    // --------------------------------------------------------

    | <assoc=right> expression EXPONENT expression

    // --------------------------------------------------------
    // LEVEL 5: MULTIPLICATION / DIVISION / MODULO
    // Left-associative.
    // --------------------------------------------------------

    | expression MULTIPLY expression
    | expression DIVIDE expression
    | expression MODULO expression

    // --------------------------------------------------------
    // LEVEL 6: ADDITION / SUBTRACTION
    // Left-associative.
    // --------------------------------------------------------

    | expression PLUS expression
    | expression MINUS expression

    // --------------------------------------------------------
    // Additional JavaScript precedence level:
    // BITWISE SHIFTS.
    // --------------------------------------------------------

    | expression LEFT_SHIFT expression
    | expression RIGHT_SHIFT expression
    | expression UNSIGNED_RIGHT_SHIFT expression

    // --------------------------------------------------------
    // LEVEL 7: RELATIONAL OPERATORS
    // --------------------------------------------------------

    | expression LESS_THAN expression
    | expression GREATER_THAN expression
    | expression LESS_EQUAL expression
    | expression GREATER_EQUAL expression
    | expression INSTANCEOF expression
    | expression IN expression

    // --------------------------------------------------------
    // LEVEL 8: EQUALITY OPERATORS
    // --------------------------------------------------------

    | expression EQUAL expression
    | expression NOT_EQUAL expression
    | expression STRICT_EQUAL expression
    | expression STRICT_NOT_EQUAL expression

    // --------------------------------------------------------
    // Additional JavaScript precedence levels:
    // BITWISE OPERATORS.
    // --------------------------------------------------------

    | expression BIT_AND expression
    | expression BIT_XOR expression
    | expression BIT_OR expression

    // --------------------------------------------------------
    // LEVEL 9: LOGICAL AND
    // Left-associative.
    // --------------------------------------------------------

    | expression LOGICAL_AND expression

    // Additional JavaScript operator:
    // Nullish coalescing.
    | expression NULLISH expression

    // --------------------------------------------------------
    // LEVEL 10: LOGICAL OR
    // Left-associative.
    // --------------------------------------------------------

    | expression LOGICAL_OR expression

    // --------------------------------------------------------
    // LEVEL 11: CONDITIONAL / TERNARY OPERATOR
    // Right-associative.
    // Example: a ? b : c ? d : e
    //
    // The "else" branch is parsed by ternaryAlternative (which restarts
    // precedence) so that  a ? b : c = d  means  a ? b : (c = d).
    // --------------------------------------------------------

    | expression QUESTION expression COLON ternaryAlternative

    // --------------------------------------------------------
    // LEVEL 12: ASSIGNMENT OPERATORS
    // Right-associative.
    // Example: a = b = 3
    // (Validity of the left side is checked after parsing, see Main.java)
    // --------------------------------------------------------

    | <assoc=right>
      expression assignmentOperator expression
    ;

ternaryAlternative
    : expression
    ;

// ============================================================
// 13. ASSIGNMENT OPERATORS
// ============================================================

assignmentOperator
    : ASSIGN
    | PLUS_ASSIGN
    | MINUS_ASSIGN
    | MULTIPLY_ASSIGN
    | DIVIDE_ASSIGN
    | MODULO_ASSIGN
    | EXPONENT_ASSIGN
    | SHIFT_LEFT_ASSIGN
    | SHIFT_RIGHT_ASSIGN
    | UNSIGNED_RIGHT_ASSIGN
    | BIT_AND_ASSIGN
    | BIT_OR_ASSIGN
    | BIT_XOR_ASSIGN
    | AND_ASSIGN
    | OR_ASSIGN
    | NULLISH_ASSIGN
    ;

// ============================================================
// 14. PRIMARY EXPRESSIONS
// ============================================================

// ORDER MATTERS: `async` is also an ordinary identifier, so the longer forms
// that start with it (async arrow, async function) must be tried first.
primaryExpression
    : arrowFunction
    | yieldExpression
    | newExpression
    | atom
    ;

atom
    : functionExpression
    | classExpression
    | NEW DOT TARGET
    | IMPORT DOT identifierName
    | IMPORT LEFT_PAREN expression (COMMA expression)? COMMA? RIGHT_PAREN
    | LEFT_PAREN expressionSequence RIGHT_PAREN
    | arrayLiteral
    | objectLiteral
    | templateLiteral
    | REGEX_LITERAL
    | literal
    | THIS
    | SUPER
    | identifier
    ;

// `new` binds to a member expression WITHOUT calls, then takes its own
// argument list:  new a.B(1).c  =  (new (a.B)(1)).c
newExpression
    : NEW newCallee arguments?
    ;

newCallee
    : newCallee DOT identifierName
    | newCallee DOT PRIVATE_IDENTIFIER
    | newCallee LEFT_BRACKET expressionSequence RIGHT_BRACKET
    | newExpression
    | atom
    ;

yieldExpression
    : YIELD ({noLineTerminatorAhead()}? (MULTIPLY expression | expression))?
    ;

// ============================================================
// 15. LITERALS
// ============================================================

literal
    : NULL
    | BOOLEAN_LITERAL
    | numericLiteral
    | STRING_LITERAL
    ;

numericLiteral
    : INTEGER_NUMBER
    | FLOAT_NUMBER
    | HEX_NUMBER
    | OCTAL_NUMBER
    | BINARY_NUMBER
    | LEGACY_OCTAL_NUMBER
    | NON_OCTAL_DECIMAL
    | BIGINT_LITERAL
    ;

// The lexer recognizes an entire template (including ${...}) as one token.
templateLiteral
    : TEMPLATE_LITERAL
    ;

// ============================================================
// 16. FUNCTION ARGUMENTS
// ============================================================

arguments
    : LEFT_PAREN argumentList? RIGHT_PAREN
    ;

argumentList
    : argument (COMMA argument)* COMMA?
    ;

argument
    : ELLIPSIS expression
    | expression
    ;

// ============================================================
// 17. ARRAY LITERALS
// ============================================================

// Elements are separated by one or more commas (extra commas = holes).
arrayLiteral
    : LEFT_BRACKET COMMA* (arrayElement (COMMA+ arrayElement)* COMMA*)? RIGHT_BRACKET
    ;

arrayElement
    : ELLIPSIS expression
    | expression
    ;

// ============================================================
// 18. OBJECT LITERALS
// ============================================================

objectLiteral
    : LEFT_BRACE propertyDefinitionList? RIGHT_BRACE
    ;

propertyDefinitionList
    : propertyDefinition (COMMA propertyDefinition)* COMMA?
    ;

propertyDefinition
    : ELLIPSIS expression
    | propertyName COLON expression
    | (GET | SET) propertyName
      LEFT_PAREN formalParameterList? RIGHT_PAREN blockStatement
    | ASYNC? MULTIPLY? propertyName
      LEFT_PAREN formalParameterList? RIGHT_PAREN blockStatement
    | bindingIdentifier (ASSIGN expression)?
    ;

propertyName
    : identifierName
    | STRING_LITERAL
    | numericLiteral
    | LEFT_BRACKET expression RIGHT_BRACKET
    ;

// ============================================================
// 19. IDENTIFIER NAMES
//
// JavaScript permits many keywords as property names.
// Examples: object.default, object.class, object.return
// ============================================================

identifierName
    : IDENTIFIER
    | BREAK | CASE | CATCH | CLASS | CONST | CONTINUE
    | DEBUGGER | DEFAULT | DELETE | DO | ELSE | EXPORT
    | EXTENDS | FINALLY | FOR | FUNCTION | IF | IMPORT
    | IN | INSTANCEOF | LET | NEW | RETURN | SUPER
    | SWITCH | THIS | THROW | TRY | TYPEOF | VAR
    | VOID | WHILE | WITH | YIELD | ENUM | AWAIT
    | IMPLEMENTS | INTERFACE | PACKAGE | PRIVATE
    | PROTECTED | PUBLIC | STATIC | ASYNC | OF
    | GET | SET | AS | FROM | TARGET
    | NULL | BOOLEAN_LITERAL
    ;
