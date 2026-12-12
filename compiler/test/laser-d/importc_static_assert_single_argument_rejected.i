// TEST_MODE: fail_compilation

/* TEST_OUTPUT:
---
laser-d/importc_static_assert_single_argument_rejected.i(11): Error: static assert:  `4LU == 2LU` is false
---
 */

/* A failing single-argument C23 `_Static_assert` is a compile-time error. */

_Static_assert(sizeof(int) == 2);
