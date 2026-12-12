// TEST_MODE: fail_compilation

/* TEST_OUTPUT:
---
laser-d/importc_function_decl_ignored_rejected.i(19): Error: undefined identifier `missing`
---
 */

/* An ignored function declaration is not visible, so calling the function is
 * an error unless a declaration is supplied in another way.
 */

#pragma function_decl(ignore, missing)

int missing(int x);

int caller(void)
{
    return missing(1);
}
