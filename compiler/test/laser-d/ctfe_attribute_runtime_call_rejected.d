// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/ctfe_attribute_runtime_call_rejected.d(21): Error: function `ctfe_attribute_runtime_call_rejected.doubled` is `@__ctfe` and cannot be used at runtime
---
*/

// A `@__ctfe` function has no object code, so calling it at run time is an
// error. The error is reported during code generation, and only the first
// such use in a module is reported.

@__ctfe int doubled(int value)
{
    return value * 2;
}

int runtimeCall(int value)
{
    return doubled(value);
}
