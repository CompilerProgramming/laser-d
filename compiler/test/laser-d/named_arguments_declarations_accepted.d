// TEST_MODE: runnable
// EXTRA_SOURCES: extra-files/named_argument_capi.i extra-files/named_argument_cimpl.i

// Parameter names come from the declaration that a call resolves to. Separate
// declarations of the same function may use different names, and the names
// in a C definition compiled elsewhere are never visible to callers of its
// header declaration.

import named_argument_capi;

// A D prototype and its definition with different parameter names. Both sets
// of names are accepted because each declaration is a candidate.
int prototyped(int first, int second);

int prototyped(int left, int right)
{
    return left - right;
}

// A D redeclaration of a C function with its own parameter names. Calls
// through it use these names; calls through the C module use the header's.
extern(C) int named_capi_subtract(int whole, int part);

extern(C) int main()
{
    // Names from the C header declaration, not from the C definition.
    if (named_argument_capi.named_capi_subtract(subtrahend: 1, minuend: 5) != 4)
        return 1;

    // Names from a C definition that is visible through the module.
    if (named_capi_defined(right: 1, left: 5) != 4)
        return 2;

    // A prototype without names: positional arguments only.
    if (named_capi_unnamed(5, 1) != 4)
        return 3;

    // Names from the local D redeclaration of the same C function.
    if (named_capi_subtract(part: 1, whole: 5) != 4)
        return 4;

    if (prototyped(second: 1, first: 5) != 4)
        return 5;
    if (prototyped(right: 1, left: 5) != 4)
        return 6;

    return 0;
}
