
// 1. Multiplication has higher precedence than addition
let a = 3 + 2 * 5;

// 2. Subtraction is left-associative
let b = 10 - 5 - 2;

// 3. Exponentiation is right-associative
let c = 2 ** 3 ** 2;

// 4. Assignment is right-associative
let x = 1;
let y = 2;
x = y = 3;

// 5. Logical AND has higher precedence than logical OR
let d = true || false && true;

// 6. Conditional operator is right-associative
let e = a ? b : c ? d : 0;

// 7. Relational operators have higher precedence than equality
let f = a < b == c > d;

// 8. Member access and function calls
let g = object.user.getName();

// 9. Postfix increment
let h = x++;

// 10. Unary operator
let i = !true;
