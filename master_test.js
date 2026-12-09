
/* =========================================================
   MASTER TEST — VALID JAVASCRIPT SYNTAX
   ========================================================= */

// 1. Variable declarations
var oldValue = 10;
let counter = 20;
const PI = 3.14159;

let a, b, c;
let x = 10, y = 20;

// 2. Primitive literals
let number = 123;
let decimal = 12.5;
let text = "Hello World";
let flag = true;
let nothing = null;
let big = 123n;

// 3. Arrays
let numbers = [1, 2, 3, 4];
let emptyArray = [];
let sparse = [1, , 3, , 5];
let nested = [[1, 2], [3, 4]];
let spreadArray = [...numbers, 5, 6];

// 4. Objects
let person = {
    name: "Omar",
    age: 21,
    active: true
};

let computed = {
    ["user" + "Name"]: "Alex"
};

let shorthand = { name, age };

let objectSpread = {
    ...person,
    country: "USA"
};

let objectMethod = {
    greet() {
        return "Hello";
    }
};

// 5. Destructuring
let [first, second] = numbers;

let [one = 1, two = 2] = [];

let [head, ...tail] = numbers;

let { name: userName, age: userAge } = person;

let { name: anotherName = "Unknown" } = person;

let { age, ...remaining } = person;

// 6. Arithmetic and operator precedence
let result1 = 3 + 2 * 5;
let result2 = (3 + 2) * 5;
let result3 = 10 - 5 - 2;
let result4 = 2 ** 3 ** 2;

let result5 = 10 / 2 + 3 * 4;

// 7. Comparison and logical operators
let comparison1 = 10 > 5;
let comparison2 = 10 === 10;
let comparison3 = 10 !== 5;

let logical1 = true && false;
let logical2 = true || false;
let logical3 = !false;

let combined = a > 10 && b < 20 || c === 30;

// 8. Conditional and assignment expressions
let maximum = a > b ? a : b;

let nestedCondition = a > b ? a : b > c ? b : c;

let assign = x = y = 100;

x += 5;
x -= 2;
x *= 3;
x /= 2;

// 9. If / else
if (counter > 10) {
    console.log("Large");
} else if (counter === 10) {
    console.log("Equal");
} else {
    console.log("Small");
}

// 10. Switch
switch (counter) {
    case 10:
        console.log("Ten");
        break;

    case 20:
        console.log("Twenty");
        break;

    default:
        console.log("Other");
}

// 11. Classic for loop
for (let i = 0; i < 10; i++) {
    console.log(i);
}

// 12. While loop
while (counter > 0) {
    counter--;
}

// 13. Do-while loop
do {
    counter++;
} while (counter < 10);

// 14. For-in
for (let key in person) {
    console.log(key);
}

// 15. For-of
for (let item of numbers) {
    console.log(item);
}

// 16. For-await-of
async function processItems() {
    for await (let item of asyncItems) {
        console.log(item);
    }
}

// 17. Break and continue
for (let i = 0; i < 10; i++) {
    if (i === 3) continue;
    if (i === 8) break;
}

// 18. Function declaration
function add(a, b) {
    return a + b;
}

// 19. Function expression
let subtract = function(a, b) {
    return a - b;
};

// 20. Anonymous function
let anonymous = function() {
    console.log("Anonymous");
};

// 21. Immediately invoked function
(function() {
    console.log("IIFE");
})();

// 22. Arrow functions
let multiply = (a, b) => a * b;

let greet = name => {
    return "Hello " + name;
};

let emptyArrow = () => 100;

// 23. Higher-order functions
function calculate(operation, a, b) {
    return operation(a, b);
}

let answer = calculate((x, y) => x + y, 10, 20);

// 24. Async functions
async function fetchData() {
    let response = await getData();
    return response;
}

let asyncArrow = async (value) => {
    return await process(value);
};

// 25. Generator functions
function* generateNumbers() {
    yield 1;
    yield 2;
    yield 3;
}

let generatorExpression = function*() {
    yield "A";
    yield "B";
};

// 26. Classes
class Animal {
    constructor(name) {
        this.name = name;
    }

    speak() {
        return this.name;
    }
}

// 27. Class inheritance
class Dog extends Animal {
    constructor(name) {
        super(name);
    }

    bark() {
        return "Woof";
    }
}

// 28. Static methods
class Calculator {
    static add(a, b) {
        return a + b;
    }
}

// 29. Try / catch / finally
try {
    let value = riskyOperation();
    console.log(value);
} catch (error) {
    console.log(error);
} finally {
    cleanup();
}

// 30. Throw
function validate(value) {
    if (value < 0) {
        throw new Error("Invalid value");
    }

    return true;
}

// 31. Nested blocks
{
    let localValue = 100;

    {
        let innerValue = 200;
        console.log(innerValue);
    }
}

// 32. Ternary inside function
function checkAge(age) {
    return age >= 18 ? "Adult" : "Minor";
}

// 33. Object and array combinations
let users = [
    { name: "Alice", age: 20 },
    { name: "Bob", age: 25 }
];

// 34. Template literals
let message = `Hello ${name}, welcome!`;

// 35. New expressions
let date = new Date();
let instance = new Animal("Cat");

// 36. Type operators
let type1 = typeof counter;
let type2 = void 0;
let type3 = delete person.age;

// 37. Labeled statements
outerLoop:
for (let i = 0; i < 5; i++) {
    for (let j = 0; j < 5; j++) {
        if (j === 2) {
            break outerLoop;
        }
    }
}

// 38. Debugger statement
debugger;

// 39. End of program
console.log("Master test completed");
