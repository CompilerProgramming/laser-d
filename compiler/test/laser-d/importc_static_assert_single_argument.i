// TEST_MODE: compilable

/* C23 allows `_Static_assert` without a message operand. Both forms are
 * accepted at file scope and in a function body.
 */

_Static_assert(sizeof(int) == 4);
_Static_assert(sizeof(long long) == 8, "long long is 64 bits");

int checked(void)
{
    _Static_assert(2 > 1);
    return 0;
}
