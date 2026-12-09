// 1. Simple object
let user = {
    name: "Omar",
    age: 22,
    active: true
};

// 2. Nested object
let person = {
    name: "Ali",
    address: {
        city: "Damascus",
        country: "Syria"
    }
};

// 3. Computed property
let key = "name";
let obj = {
    [key]: "Test"
};

// 4. Shorthand properties
let name = "Sara";
let age = 25;
let profile = { name, age };

// 5. Methods
let calculator = {
    add(a, b) {
        return a + b;
    },
    subtract(a, b) {
        return a - b;
    }
};

// 6. Spread properties
let original = { a: 1, b: 2 };
let copy = { ...original, c: 3 };

// 7. Array destructuring
let [first, second] = [10, 20];

// 8. Object destructuring
let { name: userName, age: userAge } = profile;

// 9. Default values
let [x = 10, y = 20] = [];

// 10. Rest destructuring
let [head, ...tail] = [1, 2, 3, 4];