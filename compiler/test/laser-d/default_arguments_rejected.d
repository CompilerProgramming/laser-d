// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/default_arguments_rejected.d(14): Error: undefined identifier `first`
laser-d/default_arguments_rejected.d(19): Error: cannot implicitly convert expression `"text"` of type `string` to `int`
---
*/

// A default argument is checked where the function is declared: it cannot
// refer to another parameter and must convert to the parameter type.

int earlier(int first, int second = first)
{
    return second;
}

int wrongType(int value = "text")
{
    return value;
}
