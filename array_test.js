// 1. Normal array
let a = [1, 2, 3];

// 2. One hole
let b = [1, , 3];

// 3. Multiple holes
let c = [, ,];

// 4. Trailing comma
let d = [1, 2,];

// 5. Hole followed by trailing comma
let e = [1, 2, ,];

// 6. Empty array
let f = [];

// 7. Nested sparse arrays
let g = [[1, , 3], [4, 5]];

// 8. Spread elements
let h = [...a, ...b];