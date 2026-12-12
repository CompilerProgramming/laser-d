// TEST_MODE: fail_compilation

/* TEST_OUTPUT:
---
laser-d/importc_construct_pragmas_rejected.i(11): Error: `consider` or `ignore` expected to follow `#pragma function_def(` not `drop`
---
 */

/* A construct-consideration pragma takes `ignore` or `consider`. */

#pragma function_def(drop, unused)

int unused(void) { return 0; }
