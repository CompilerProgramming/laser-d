// TEST_MODE: runnable
// EXTRA_SOURCES: extra-files/default_argument_counter.i

// CHANGE DETECTOR, NOT A LANGUAGE GUARANTEE.
//
// Laser-D leaves argument evaluation order unspecified, and programs must not
// depend on it (spec-markdown/expression.md, "Argument evaluation order").
// This test records the order the compiler currently uses, inherited from
// upstream DMD: left to right in parameter order after named arguments are
// matched, with an omitted default evaluated at its own parameter position,
// struct literals in field order, and extern(C) callees the same as D ones.
//
// If an upstream DMD update makes this test fail, update the informational
// description in the specification and this test; do not change the compiler
// to preserve the old order.

import default_argument_counter;

alias next = default_argument_next;

struct Order
{
    int a;
    int b;
    int c;
}

struct Constructed
{
    Order order;

    this(int a, int b, int c)
    {
        order = Order(a, b, c);
    }
}

Order three(int a, int b, int c)
{
    return Order(a, b, c);
}

Order skipped(int a, int b = next(), int c = 0)
{
    return Order(a, b, c);
}

extern(C) Order cThree(int a, int b, int c)
{
    return Order(a, b, c);
}

Order ufcsThree(int a, int b, int c)
{
    return Order(a, b, c);
}

// Returns true when a, b, c were produced by the three counter values that
// followed `base`, in that order.
bool inOrder(Order order, int base)
{
    return order.a == base + 1 && order.b == base + 2 && order.c == base + 3;
}

extern(C) int main()
{
    int base = next();
    if (!inOrder(three(next(), next(), next()), base))
        return 1;

    base = next();
    if (!inOrder(three(c: next(), b: next(), a: next()), base))
        return 2;

    base = next();
    if (!inOrder(three(next(), c: next(), b: next()), base))
        return 3;

    base = next();
    if (!inOrder(skipped(c: next(), a: next()), base))
        return 4;

    base = next();
    if (!inOrder(cThree(c: next(), b: next(), a: next()), base))
        return 5;

    base = next();
    Order literal = Order(c: next(), b: next(), a: next());
    if (!inOrder(literal, base))
        return 6;

    base = next();
    Constructed constructed = Constructed(c: next(), b: next(), a: next());
    if (!inOrder(constructed.order, base))
        return 7;

    base = next();
    if (!inOrder(next().ufcsThree(c: next(), b: next()), base))
        return 8;

    return 0;
}
