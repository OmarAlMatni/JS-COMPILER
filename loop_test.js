
// 1. Classic for loop
for (let i = 0; i < 10; i++) {
    console.log(i);
}

// 2. While loop
let x = 0;
while (x < 5) {
    x++;
}

// 3. Do-while loop
do {
    x--;
} while (x > 0);

// 4. For-in loop
for (let key in user) {
    console.log(key);
}

// 5. For-of loop
for (let item of items) {
    console.log(item);
}

// 6. For-await-of loop
async function processItems() {
    for await (let item of asyncItems) {
        console.log(item);
    }
}

// 7. Nested loops
for (let i = 0; i < 3; i++) {
    for (let j = 0; j < 3; j++) {
        console.log(i, j);
    }
}

// 8. Break and continue
for (let i = 0; i < 10; i++) {
    if (i === 3) continue;
    if (i === 8) break;
}
