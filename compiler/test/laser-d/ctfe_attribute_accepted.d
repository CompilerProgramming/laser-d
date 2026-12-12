// TEST_MODE: runnable

// A `@__ctfe` function runs only during compile-time evaluation. It may be
// called from other compile-time contexts, and its results may be used at
// run time, but no object code is generated for it. See
// ctfe_attribute_runtime_call_rejected.d and ctfe_attribute_address_rejected.d.

@__ctfe int squareTable(int count)
{
    int total;
    foreach (value; 0 .. count)
        total += value * value;
    return total;
}

@__ctfe int doubled(int value)
{
    return squareTable(value) * 2;
}

enum int sumOfSquares = squareTable(4);
immutable int doubledSum = doubled(3);

static assert(sumOfSquares == 14);
static assert(doubledSum == 10);

extern(C) int main()
{
    if (sumOfSquares != 14)
        return 1;
    if (doubledSum != 10)
        return 2;

    int[doubled(2)] buffer;
    static assert(buffer.length == 2);
    return 0;
}
