
lexer grammar JavaScriptErrors;



UNTERMINATED_DOUBLE_STRING
    : '"'  ( '\\' ( '\r'? '\n' | . ) | ~["\\\r\n] )* ( '\r'? '\n' | EOF ) ;

UNTERMINATED_SINGLE_STRING
    : '\'' ( '\\' ( '\r'? '\n' | . ) | ~['\\\r\n] )* ( '\r'? '\n' | EOF ) ;

UNTERMINATED_TEMPLATE
    : '`' ( '\\' . | ~[`\\] )* EOF ;


INVALID_HEX    : '0' [xX] [a-zA-Z0-9_]* ; 

INVALID_BINARY : '0' [bB] [a-zA-Z0-9_]* ;

INVALID_OCTAL  : '0' [oO] [a-zA-Z0-9_]* ;

INVALID_SEPARATOR
    : [0-9]* '_' '_' [a-zA-Z0-9_]*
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


INVALID_NUMBER_SUFFIX
    : [0-9] ( '_'? [0-9] )* ( '.' [0-9_]* )? ( [eE] [+-]? [0-9] ( '_'? [0-9] )* )? 'n'? [a-zA-Z_$] [a-zA-Z0-9_$]*
    | '.' [0-9] [0-9_]* ( [eE] [+-]? [0-9] ( '_'? [0-9] )* )? 'n'? [a-zA-Z_$] [a-zA-Z0-9_$]*
    ;


ERROR_CHAR : . ;