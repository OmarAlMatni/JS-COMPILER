// 1. Missing semicolon is generally allowed in JavaScript,
// so this is NOT necessarily invalid:
let x = 10

// 2. Missing closing parenthesis
if (x > 5 {
    console.log(x);
}

// 3. Missing variable initializer expression
let y = ;

// 4. Missing function parameter separator
function test(a b) {
    return a + b;
}

// 5. Missing closing brace
function broken() {
    let a = 10;

// 6. Invalid array syntax
let numbers = [1, 2, , ,];

// 7. Missing condition
if () {
    console.log("Hello");
}

// 8. Invalid switch syntax
switch (x) {
    case:
        break;
}