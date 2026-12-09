
parser grammar JavaScriptParser;

options {
    tokenVocab = JavaScriptLexer;
}

// ============================================================
// 1. PROGRAM STRUCTURE
// ============================================================

program
    : statement* EOF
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
    : expression SEMICOLON?
    ;

debuggerStatement
    : DEBUGGER SEMICOLON?
    ;

labeledStatement
    : IDENTIFIER COLON statement
    ;

// ============================================================
// 2. VARIABLE DECLARATIONS AND BINDING PATTERNS
// ============================================================

variableStatement
    : variableDeclaration SEMICOLON?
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

bindingIdentifier
    : IDENTIFIER
    ;

bindingElement
    : bindingPattern (ASSIGN expression)?
    ;

arrayBindingPattern
    : LEFT_BRACKET
      (COMMA | bindingElement COMMA)*
      (ELLIPSIS bindingIdentifier | bindingElement)?
      RIGHT_BRACKET
    ;

objectBindingPattern
    : LEFT_BRACE
      (bindingProperty (COMMA bindingProperty)* COMMA?)?
      RIGHT_BRACE
    ;

bindingProperty
    : ELLIPSIS bindingIdentifier
    | propertyName COLON bindingElement
    | bindingIdentifier (ASSIGN expression)?
    ;


// ============================================================
// 3. CONDITIONAL STATEMENTS
// ============================================================

ifStatement
    : IF LEFT_PAREN expression RIGHT_PAREN statement
      (ELSE statement)?
    ;

// ============================================================
// 4. LOOPS
// ============================================================


iterationStatement
    : WHILE LEFT_PAREN expression RIGHT_PAREN statement
    | DO statement WHILE LEFT_PAREN expression RIGHT_PAREN SEMICOLON?
    | FOR AWAIT LEFT_PAREN forAwaitOfControl RIGHT_PAREN statement
    | FOR LEFT_PAREN forControl RIGHT_PAREN statement
    ;

forAwaitOfControl
    : variableDeclaration OF expression
    | expression OF expression
    ;


forControl
    : variableDeclaration IN expression
    | variableDeclaration OF expression
    | expression IN expression
    | expression OF expression
    | expression? SEMICOLON expression? SEMICOLON expression?
    | variableDeclaration SEMICOLON expression? SEMICOLON expression?
    ;

// ============================================================
// 5. SWITCH STATEMENT
// ============================================================

switchStatement
    : SWITCH LEFT_PAREN expression RIGHT_PAREN
      LEFT_BRACE switchClause* RIGHT_BRACE
    ;

switchClause
    : CASE expression COLON statement*
    | DEFAULT COLON statement*
    ;

// ============================================================
// 6. FUNCTION DECLARATIONS AND EXPRESSIONS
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
    : formalParameter (COMMA formalParameter)* COMMA?
    ;

formalParameter
    : ELLIPSIS bindingPattern
    | bindingPattern (ASSIGN expression)?
    ;

returnStatement
    : RETURN expression? SEMICOLON?
    ;

breakStatement
    : BREAK bindingIdentifier? SEMICOLON?
    ;

continueStatement
    : CONTINUE bindingIdentifier? SEMICOLON?
    ;

throwStatement
    : THROW expression SEMICOLON?
    ;

// ============================================================
// 7. ARROW FUNCTIONS
// ============================================================

arrowFunction
    : ASYNC? arrowParameters ARROW
      (expression | blockStatement)
    ;

arrowParameters
    : bindingIdentifier
    | LEFT_PAREN formalParameterList? RIGHT_PAREN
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
    : WITH LEFT_PAREN expression RIGHT_PAREN statement
    ;

// ============================================================
// 10. CLASS DECLARATIONS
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
    | STATIC? propertyName LEFT_PAREN formalParameterList? RIGHT_PAREN
      blockStatement
    | STATIC? propertyName ASSIGN expression SEMICOLON?
    ;

// ============================================================
// 11. EXPRESSIONS
//
// IMPORTANT:
// All operators are handled by ONE directly left-recursive
// expression rule.
//
// Recursive alternatives are ordered from HIGHER precedence
// to LOWER precedence.
//
// <assoc=right> is used for right-associative operations.
// ============================================================

expression

    // --------------------------------------------------------
    // LEVEL 1: PRIMARY EXPRESSIONS AND MEMBER ACCESS
    // Highest precedence.
    // --------------------------------------------------------

    : primaryExpression

    // Function calls.
    | expression arguments

    // Dot member access: object.property
    | expression DOT identifierName

    // Computed member access: object[index]
    | expression LEFT_BRACKET expression RIGHT_BRACKET

    // Optional chaining.
    | expression OPTIONAL_CHAIN identifierName
    | expression OPTIONAL_CHAIN LEFT_BRACKET expression RIGHT_BRACKET
    | expression OPTIONAL_CHAIN arguments

    // --------------------------------------------------------
    // LEVEL 2: POSTFIX OPERATORS
    // --------------------------------------------------------

    | expression INCREMENT
    | expression DECREMENT

    // --------------------------------------------------------
    // LEVEL 3: PREFIX / UNARY OPERATORS
    // --------------------------------------------------------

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
    // --------------------------------------------------------

    | <assoc=right>
      expression QUESTION expression COLON expression

    // --------------------------------------------------------
    // LEVEL 12: ASSIGNMENT OPERATORS
    // Right-associative.
    // Example: a = b = 3
    // --------------------------------------------------------

    | <assoc=right>
      expression assignmentOperator expression
    ;

// ============================================================
// 12. ASSIGNMENT OPERATORS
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
// 13. PRIMARY EXPRESSIONS
// ============================================================

primaryExpression
    : bindingIdentifier
    | literal
    | THIS
    | SUPER
    | arrayLiteral
    | objectLiteral
    | functionExpression
    | arrowFunction
    | classExpression
    | templateLiteral
    | yieldExpression
    | NEW expression arguments?
    | LEFT_PAREN expression RIGHT_PAREN
    ;

yieldExpression
    : YIELD expression?
    | YIELD MULTIPLY expression
    ;

// ============================================================
// 14. LITERALS
// ============================================================

literal
    : NULL
    | BOOLEAN_LITERAL
    | INTEGER_NUMBER
    | FLOAT_NUMBER
    | HEX_NUMBER
    | OCTAL_NUMBER
    | BINARY_NUMBER
    | LEGACY_OCTAL_NUMBER
    | NON_OCTAL_DECIMAL
    | BIGINT_LITERAL
    | STRING_LITERAL
    ;

// The lexer currently recognizes an entire template as one token.
templateLiteral
    : TEMPLATE_LITERAL
    ;

// ============================================================
// 15. FUNCTION ARGUMENTS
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
// 16. ARRAY LITERALS
// ============================================================



arrayLiteral
    : LEFT_BRACKET (COMMA | arrayElement)* RIGHT_BRACKET
    ;

arrayElement
    : ELLIPSIS expression
    | expression
    ;


// ============================================================
// 17. OBJECT LITERALS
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
    | bindingIdentifier (ASSIGN expression)?
    | propertyName LEFT_PAREN formalParameterList? RIGHT_PAREN
      blockStatement
    ;

propertyName
    : identifierName
    | STRING_LITERAL
    | INTEGER_NUMBER
    | FLOAT_NUMBER
    | LEFT_BRACKET expression RIGHT_BRACKET
    ;

// ============================================================
// 18. IDENTIFIER NAMES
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
    ;
