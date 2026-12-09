
// 1. Empty statements
;
;;
let x = 10;;;

// 2. Nested parentheses
let a = (((((10)))));
let b = (x + (y * (z + 1)));

// 3. Operator precedence
let p1 = a + b * c;
let p2 = a * b + c;
let p3 = a ** b ** c;
let p4 = a - b - c;
let p5 = a = b = c;
let p6 = a || b && c;
let p7 = a ?? b || c;

// 4. Unary and postfix combinations
let u1 = !a;
let u2 = ~a;
let u3 = -a;
let u4 = +a;
let u5 = typeof a;
let u6 = void a;

// 5. Chained member access
let chain1 = user.profile.name;
let chain2 = user.getProfile().getName();
let chain3 = array[0].user.name;
let chain4 = object.method().property[0];

// 6. Optional chaining
let optional1 = user?.name;
let optional2 = user?.profile?.name;
let optional3 = user?.getName();
let optional4 = user?.items[0];

// 7. Nullish coalescing
let nullish1 = value ?? "default";
let nullish2 = a ?? b ?? c;

// 8. Mixed conditional expressions
let condition1 = a ? b : c;
let condition2 = a ? b : c ? d : e;
let condition3 = a ? (b ? c : d) : e;

// 9. Arrays with holes
let array1 = [,];
let array2 = [,,];
let array3 = [1,,2,,3,];
let array4 = [1, 2, ...otherArray];

// 10. Nested destructuring
let [[a1, a2], [b1, b2]] = matrix;

let {
    user: {
        name: nestedName,
        age: nestedAge
    }
} = data;

// 11. Object property variations
let obj1 = {
    name,
    age,
    greet() {
        return "Hello";
    }
};

let obj2 = {
    ["dynamic" + "Key"]: 10
};

let obj3 = {
    ...obj1,
    active: true
};

// 12. Function parameter edge cases
function defaults(a = 10, b = 20) {
    return a + b;
}

function restParameters(...args) {
    return args;
}

function mixedParameters(a, b = 10, ...rest) {
    return rest;
}

// 13. Arrow function variations
let arrow1 = x => x * 2;
let arrow2 = (x) => x * 2;
let arrow3 = (x, y) => x + y;
let arrow4 = () => {};
let arrow5 = async x => await process(x);

// 14. Nested functions
function outer() {
    function middle() {
        function inner() {
            return 10;
        }

        return inner();
    }

    return middle();
}

// 15. Generator yield variations
function* generator() {
    yield 1;
    yield* anotherGenerator;
    return 2;
}

// 16. Nested control flow
if (a) {
    if (b) {
        if (c) {
            console.log("Deep nesting");
        }
    }
}

// 17. Switch edge cases
switch (value) {
    case 1:
    case 2:
    case 3:
        break;

    default:
        break;
}

// 18. Empty switch
switch (x) {}

// 19. Nested loops
for (let i = 0; i < 3; i++) {
    while (condition) {
        do {
            console.log(i);
        } while (anotherCondition);
    }
}

// 20. Labeled loops
outer:
for (let i = 0; i < 5; i++) {
    inner:
    for (let j = 0; j < 5; j++) {
        if (j === 3) {
            continue inner;
        }

        if (i === 4) {
            break outer;
        }
    }
}

// 21. Try / catch / finally variations
try {
    throw new Error("Test");
} catch (error) {
    console.log(error);
} finally {
    console.log("Finished");
}

// 22. Empty blocks
function emptyFunction() {}
if (true) {}
while (false) {}

// 23. Multiple declarations
let x1 = 1, x2 = 2, x3 = 3;
const y1 = 4, y2 = 5;

// 24. Nested object and array expressions
let complex = {
    users: [
        { name: "A", scores: [10, 20] },
        { name: "B", scores: [30, 40] }
    ]
};

// 25. Function calls with nested arguments
let result = calculate(
    add(1, 2),
    multiply(3, 4),
    subtract(10, 5)
);

// 26. Multiple operators in one expression
let complicated = a + b * c - d / e % f;

// 27. Class edge cases
class Base {
    constructor(value) {
        this.value = value;
    }

    getValue() {
        return this.value;
    }
}

class Derived extends Base {
    constructor(value) {
        super(value);
    }

    getDouble() {
        return this.value * 2;
    }
}

// 28. Async generator
async function* asyncGenerator() {
    yield await getValue();
}

// 29. Template literals
let template1 = `Simple text`;
let template2 = `Hello ${name}`;
let template3 = `Value: ${calculate(1, 2)}`;

// 30. Final expression
console.log("Edge cases completed");
