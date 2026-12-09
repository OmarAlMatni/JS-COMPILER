// Switch statement
let status = 1;

switch (status) {
    case 1:
        status = 10;
        break;
    case 2:
        status = 20;
        break;
    default:
        status = 0;
}

// Try/catch/finally
try {
    throw new Error("Something went wrong");
} catch (err) {
    console.log(err);
} finally {
    console.log("Finished");
}

// Do-while
let i = 0;
do {
    i++;
} while (i < 5);

// For-of
for (let item of numbers) {
    console.log(item);
}

// For-in
for (let key in person) {
    console.log(key);
}

// Unary operators
let a = !true;
let b = typeof x;
let c = -5;
let d = ~10;

// Logical operators
let result = true && false || true;

// Ternary operator
let value = result ? 10 : 20;

// Nested functions
function outer(a) {
    function inner(b) {
        return a + b;
    }
    return inner(5);
}