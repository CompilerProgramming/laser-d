// TEST_MODE: runnable
// EXTRA_SOURCES: extra-files/default_argument_counter.i

// Default arguments are ordinary expressions evaluated at each call site that
// omits the argument, as in D. They need not be compile-time constants.

import default_argument_counter;

extern(C) int abs(int value);

int twice(int value)
{
    return 2 * value;
}

int scale(int value, int factor = 2)
{
    return value * factor;
}

int callsD(int value, int doubled = twice(3))
{
    return value + doubled;
}

int callsC(int value, int magnitude = abs(-4))
{
    return value + magnitude;
}

int counted(int value = default_argument_next())
{
    return value;
}

int skipped(int first, int counter = default_argument_next(), int last = 0)
{
    return counter;
}

int line(int value = __LINE__)
{
    return value;
}

// A constant default still works during compile-time execution.
static assert(scale(21) == 42);

extern(C) int main()
{
    if (scale(21) != 42)
        return 1;
    if (callsD(1) != 7)
        return 2;
    if (callsC(1) != 5)
        return 3;

    // Each omitted argument evaluates the default again.
    if (counted() != 1)
        return 4;
    if (counted() != 2)
        return 5;

    // A supplied argument does not evaluate the default.
    if (counted(10) != 10)
        return 6;
    if (counted() != 3)
        return 7;

    // Skipping a parameter with a named argument evaluates its default too.
    if (skipped(0, last: 1) != 4)
        return 8;

    // `__LINE__` takes the line of the call site.
    if (line() != 75)
        return 9;
    if (line() != 77)
        return 10;

    // A required parameter may follow a defaulted one. It must always be
    // supplied: by name, or positionally together with the defaulted one.
    if (middleDefault(1, 5, 3) != 153)
        return 11;
    if (middleDefault(1, last: 3) != 123)
        return 12;
    if (middleDefault(last: 4, first: 1) != 124)
        return 13;

    return 0;
}

int middleDefault(int first, int middle = 2, int last)
{
    return first * 100 + middle * 10 + last;
}
