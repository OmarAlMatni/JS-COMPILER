
// 1. Anonymous function
let anonymous = function(x, y) {
    return x + y;
};

// 2. Immediately Invoked Function Expression (IIFE)
(function() {
    console.log("IIFE executed");
})();

// 3. Higher-order function
function applyOperation(callback, value) {
    return callback(value);
}

let result = applyOperation(function(x) {
    return x * 2;
}, 10);

// 4. Higher-order function with arrow callback
let numbers = [1, 2, 3];

let doubled = numbers.map(x => x * 2);

// 5. Async function
async function fetchData() {
    let result = await getData();
    return result;
}

// 6. Async arrow function
const loadData = async () => {
    return await getData();
};

// 7. Generator function
function* generateNumbers() {
    yield 1;
    yield 2;
    yield 3;
}

// 8. Generator function expression
const generator = function* () {
    yield "A";
    yield "B";
};
