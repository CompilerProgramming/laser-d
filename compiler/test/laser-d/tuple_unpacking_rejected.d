// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/tuple_unpacking_rejected.d(24): Error: basic type expected, not `(`
laser-d/tuple_unpacking_rejected.d(24): Error: function declaration without return type
laser-d/tuple_unpacking_rejected.d(24):        Note that constructors are always named `this`
laser-d/tuple_unpacking_rejected.d(24): Error: found `=` instead of statement
---
*/

// Tuple unpacking (DIP 1053) exists in D only behind `-preview=tuples`, which
// Laser-D rejects. Without the preview the syntax does not parse.

struct Pair
{
    int first;
    int second;
}

int unpack()
{
    auto (first, second) = Pair(1, 2).tupleof;
    return first + second;
}
