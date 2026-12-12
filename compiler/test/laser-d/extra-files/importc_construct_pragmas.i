/* C translation unit for importc_construct_pragmas_accepted.d. */

/* Definitions of `scale` and `limit` are ignored from here on. Laser-D
 * supplies `scale`. */
#pragma function_def(ignore, scale, limit)
int scale(int x);
int scale(int x) { return x * 1000; }

/* `limit` is considered again, so its definition here is used. */
#pragma function_def(consider, limit)
int limit(int x) { return x > 100 ? 100 : x; }

/* A declaration ignored and then considered again is visible as usual. */
#pragma function_decl(ignore, twice)
#pragma function_decl(consider, twice)
int twice(int x);
int twice(int x) { return x * 2; }

int combined(int x)
{
    return limit(scale(x)) + twice(x);
}
