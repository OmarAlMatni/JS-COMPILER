
// 1. Basic array destructuring
let [a, b] = [1, 2];

// 2. Array defaults
let [x = 10, y = 20] = [];

// 3. Array rest
let [head, ...tail] = [1, 2, 3, 4];

// 4. Array holes
let [first, , third] = [1, 2, 3];

// 5. Nested array destructuring
let [[n1, n2], n3] = [[1, 2], 3];

// 6. Basic object destructuring
let {name, age} = user;

// 7. Renamed properties
let {name: userName, age: userAge} = user;

// 8. Object defaults
let {city = "Unknown"} = user;

// 9. Renamed property with default
let {country: userCountry = "Unknown"} = user;

// 10. Object rest
let {id, ...remaining} = user;

// 11. Nested object destructuring
let {address: {city: userCity}} = user;

// 12. Nested array and object patterns
let [{name: firstName}, ...otherUsers] = users;
