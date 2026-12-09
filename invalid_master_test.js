
// INVALID TEST 1: Missing semicolon is generally valid
// through automatic semicolon insertion, so this is NOT
// included as an expected error.

// 1. Missing expression
let a = ;

// 2. Missing closing parenthesis
if (x > 10 {
    console.log(x);
}

// 3. Missing opening parenthesis
while x < 10) {
    x++;
}

// 4. Missing variable name
let = 10;

// 5. Missing function name
function (a, b) {
    return a + b;
}

// 6. Missing parameter separator
function add(a b) {
    return a + b;
}

// 7. Missing function body closing brace
function brokenFunction() {
    let x = 10;

// 8. Missing condition
if () {
    console.log("Invalid");
}

// 9. Invalid switch case
switch (x) {
    case:
        break;
}

// 10. Missing switch closing brace
switch (x) {
    case 1:
        break;

// 11. Invalid variable declaration
const = 100;

// 12. Missing array closing bracket
let arr = [1, 2, 3;

// 13. Missing object closing brace
let obj = {
    name: "Test",
    age: 20;

// 14. Missing function call closing parenthesis
console.log("Hello";

// 15. Invalid arrow function
let arrow = => 100;

// 16. Missing ternary alternative
let result = condition ? true : ;

// 17. Invalid try statement
try {
    riskyOperation();
}

// 18. Catch without parameter parentheses
try {
    riskyOperation();
} catch {
    console.log("Error");
}

// 19. Invalid class declaration
class {
    constructor() {}
}

// 20. Missing for-loop separator
for (let i = 0 i < 10; i++) {
    console.log(i);
}

// 21. Missing while condition
while () {
    doSomething();
}

// 22. Invalid destructuring
let [a, b = ] = values;

// 23. Missing return expression is valid,
// so this is not an error:
function emptyReturn() {
    return;
}

// 24. Invalid assignment target
10 = x;

// 25. Missing closing parenthesis in function call
calculate(10, 20;

// 26. Invalid object property
let invalidObject = {
    name:
};

// 27. Missing throw expression
throw;

// 28. Invalid array expression
let invalidArray = [1, 2, +];

// 29. Missing class method parameter closing parenthesis
class Broken {
    method(a, b {
        return a + b;
    }
}

// 30. Invalid conditional expression
let badCondition = x ? : y;

// 31. Invalid for-await classic loop
async function invalidAsyncLoop() {
    for await (let i = 0; i < 10; i++) {
        console.log(i);
    }
}

// Valid statement after errors, for recovery testing
let recoveryTest = 999;
console.log(recoveryTest);
