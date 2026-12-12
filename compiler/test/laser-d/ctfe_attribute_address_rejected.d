// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/ctfe_attribute_address_rejected.d(20): Error: function `ctfe_attribute_address_rejected.doubled` is `@__ctfe` and cannot be used at runtime
---
*/

// Taking the address of a `@__ctfe` function would need object code for it,
// so it is an error.

@__ctfe int doubled(int value)
{
    return value * 2;
}

int function(int) address()
{
    return &doubled;
}
