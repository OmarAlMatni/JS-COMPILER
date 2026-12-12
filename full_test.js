#!/usr/bin/env node
// ============================================================
// full_test.js  -  a VALID program: the parser must report
// 0 lexical errors and 0 syntax errors.
// ============================================================

// ---- 1. Modules ------------------------------------------------
import fs from 'fs';
import { readFile, writeFile as write } from 'fs/promises';
import * as path from 'path';
export const VERSION = "1.0.0";
export function helper() { return 1; }
export default class Main {}

// ---- 2. Declarations and literals --------------------------------
var oldStyle = 10;
let counter = 0, total = 100;
const PI = 3.14159, HEX = 0xFF, OCT = 0o755, BIN = 0b1010, BIG = 9007199254740993n;
const SEP = 1_000_000, EXP = 1.5e-3, DOT = .5;
const single = 'It\'s "quoted"', double = "say \"hi\"", escaped = 'a\/b \d \. \- \u0041 \x41';
const continued = "line one \
line two";
const flags = [true, false, null, undefined];

// ---- 3. Contextual keywords are ordinary names --------------------
let get = 1, set = 2, of = 3, from = 4, target = 5, as = 6, async = 7;
const bag = { get, set, of, from, target, as, async };

// ---- 4. Operators and precedence ----------------------------------
let r1 = 1 + 2 * 3 - 4 / 2 % 3;
let r2 = 2 ** 3 ** 2;
let r3 = a | b ^ c & d;
let r4 = a < b == c > d;
let r5 = a || b && c;
let r6 = (a ?? b) || c;
let r7 = !a && -b + +c - ~d;
let r8 = typeof a === 'string' ? void 0 : delete obj.key;
let r9 = a ? b : c ? d : e;
let r10 = x = y = z;
x += 1; x -= 1; x *= 2; x /= 2; x %= 3; x **= 2;
x <<= 1; x >>= 1; x >>>= 1; x &= 1; x |= 1; x ^= 1;
x &&= y; x ||= y; x ??= y;
let shifts = 1 << 2 >> 1 >>> 1;
let cmp = a <= b && c >= d && e !== f && g != h && i instanceof J && 'k' in l;

// ---- 5. Increment / decrement, comma operator -----------------------
++counter; --counter; counter++; counter--;
let both = ++i + j--;
for (let i = 0, j = 10; i < j; i++, j--) { total += i * j; }
let seq = (1, 2, 3);

// ---- 6. Division vs regex -------------------------------------------
let half = total / 2 / 3;
let ratio = (a + b) / 2;
let hit = /ab+c/gi.test(text);
let parts = text.replace(/\s+/g, ' ').split(/[,;]/);
let slash = /[/]+\//.test(path);
function matches(s) { return /^\d+$/.test(s); }
if (ready) /done/.test(status);
let down = 10; while (down --> 0) { total++; }

// ---- 7. Templates ------------------------------------------------------
const t1 = `plain text`;
const t2 = `Hello ${name}, you are ${age + 1} years old`;
const t3 = `nested ${ `inner ${deep}` } and ${ { a: 1 }.a } and ${ "}" }`;
const t4 = `multi
line
text`;
const tagged = tag`a ${1} b ${2}`;

// ---- 8. Arrays and objects ---------------------------------------------
const arr = [1, 2, 3], holes = [1, , 3, ,], empty = [], spread = [...arr, 4, ...[5, 6]];
const obj = {
  name: 'x', 'quoted-key': 1, 42: 'num', [computed + 'Key']: true,
  shorthand, method() { return 1; }, arrow: () => 2,
  get value() { return this._v; }, set value(v) { this._v = v; },
  async load() { await fetchIt(); }, *gen() { yield 1; }, async *agen() { yield await 1; },
  ...other, default: 1, class: 2, new: 3,
};

// ---- 9. Destructuring -----------------------------------------------------
const [first, , third = 3, ...others] = arr;
const [[n1, n2], [n3]] = matrix;
const [...[last1, last2]] = arr;
const { a1, b1: renamed, c1 = 10, d1: { deep1 } = {}, ...restProps } = obj;
[x, y] = [y, x];
({ x, y } = point);

// ---- 10. Functions ----------------------------------------------------------
function add(a, b) { return a + b; }
function defaults(a = 1, { b, c } = {}, [d, e] = [], ...rest) { return rest; }
function onlyRest(...args) { return args; }
function patternRest(...[p, q]) { return p + q; }
const anon = function () { return 1; };
const named = function fact(n) { return n <= 1 ? 1 : n * fact(n - 1); };
async function fetchIt() { const res = await fetch(url); return await res.json(); }
function* counterGen() { let i = 0; while (true) { const reset = yield i++; if (reset) i = 0; } }
function* delegating() { yield* counterGen(); yield* [1, 2]; }
async function* ticker() { for (let i = 0; i < 3; i++) { yield await delay(i); } }

// ---- 11. Arrow functions / higher-order ---------------------------------------
const sq = x => x * x;
const sum = (a, b) => a + b;
const noArgs = () => 42;
const block = (a, b) => { const c = a + b; return c; };
const emptyBody = () => {};
const retObj = () => ({ ok: true });
const asyncArrow = async x => await sq(x);
const asyncArrow2 = async (a, b) => { await delay(a); return b; };
const compose = (f, g) => x => f(g(x));
const curried = a => b => c => a + b + c;
const mapped = arr.map(x => x * 2).filter(x => x > 2).reduce((p, c) => p + c, 0);
const restArrow = (first, ...more) => more.length;

// ---- 12. IIFE and friends -------------------------------------------------------
(function () { console.log('iife'); })();
(function () { console.log('iife alt'); }());
(() => { console.log('arrow iife'); })();
(async () => { await fetchIt(); })();
(function (a, b) { return a + b; })(1, 2);
!function () { console.log('bang iife'); }();

// ---- 13. Control flow -------------------------------------------------------------
if (a) b(); else if (c) d(); else { e(); }
if (a) if (b) c(); else d();
for (let i = 0; i < 3; ++i) { continue; }
for (;;) { break; }
for (const key in obj) { console.log(key); }
for (const item of arr) { console.log(item); }
for (const [k, v] of Object.entries(obj)) { console.log(k, v); }
async function loop() { for await (const chunk of ticker()) { console.log(chunk); } }
while (counter < 5) counter++;
do { counter--; } while (counter > 0)
do counter++; while (counter < 3)
outer: for (let i = 0; i < 3; i++) {
  inner: for (let j = 0; j < 3; j++) {
    if (j === 1) continue inner;
    if (i === 2) break outer;
  }
}
switch (counter) {
  case 0: case 1: total = 1; break;
  case 2: { total = 2; break; }
  default: total = 0;
}
try { risky(); } catch (err) { handle(err); } finally { cleanup(); }
try { risky(); } catch { handle(); }
try { risky(); } finally { cleanup(); }
try { throw new Error("boom"); } catch ({ message }) { console.log(message); }
debugger;

// ---- 14. Classes ----------------------------------------------------------------------
class Animal {
  static count = 0;
  static #registry = [];
  #secret = 42;
  name;
  legs = 4;
  constructor(name) { super_ok: { this.name = name; } Animal.count++; }
  get secret() { return this.#secret; }
  set secret(v) { this.#secret = v; }
  speak() { return `${this.name} makes a sound`; }
  static create(name) { return new Animal(name); }
  async load() { return await fetchIt(); }
  *items() { yield this.name; }
  async *stream() { yield this.name; }
  #privateMethod() { return this.#secret; }
  has(o) { return o.#secret !== undefined; }
  static { Animal.#registry.push('init'); }
  [Symbol.iterator]() { return this.items(); }
  ['computed' + 'Name']() {}
}
class Dog extends Animal {
  constructor(name) { super(name); this.legs = 4; }
  speak() { return super.speak() + ' (woof)'; }
}
const Expr = class Inner extends (cond ? Animal : Object) {};

// ---- 15. new, member access, optional chaining -------------------------------------------
const d1 = new Date();
const d2 = new Date;
const d3 = new Foo(1, 2).bar;
const d4 = new a.b.C(1);
const d5 = new (getClass())();
const nt = function () { return new.target; };
const deepAccess = user.profile.items[0].name;
const chained = user?.profile?.['key']?.method?.(1, 2) ?? 'none';
const callChain = obj.method().other().third[0](1);

// ---- 16. Automatic semicolon insertion ------------------------------------------------------
let asi1 = 1
let asi2 = 2
const asi3 = asi1 + asi2
function noSemi() {
  return
}
function withValue() {
  return asi1 +
    asi2
}
let incr = 0
++incr
const fnAfter = function () {}
;[1, 2].forEach(n => n)
class Fields {
  a = 1
  b = 2
  static c
  m() {}
}

// ---- 17. Comments in odd places -----------------------------------------------------------------
let /* inline */ withComment = /* here */ 1; // trailing
/* multi
   line
   comment */
let afterComment = 2 /* then newline
*/ + 3;

export { asi1, asi2 as second };
export * from 'other';