// TEST_MODE: fail_compilation
// EXTRA_SOURCES: extra-files/named_argument_capi.i

/*
TEST_OUTPUT:
---
laser-d/named_arguments_declarations_rejected.d(29): Error: function `named_capi_subtract` is not callable using argument types `(int, int)`
laser-d/named_arguments_declarations_rejected.d(29):        no parameter named `a`
laser-d/extra-files/named_argument_capi.i(4):        `named_argument_capi.named_capi_subtract(int minuend, int subtrahend)` declared here
laser-d/named_arguments_declarations_rejected.d(34): Error: function `named_capi_unnamed` is not callable using argument types `(int, int)`
laser-d/named_arguments_declarations_rejected.d(34):        no parameter named `x`
laser-d/extra-files/named_argument_capi.i(7):        `named_argument_capi.named_capi_unnamed(int, int)` declared here
laser-d/named_arguments_declarations_rejected.d(39): Error: function `unnamedPrototype` is not callable using argument types `(int, int)`
laser-d/named_arguments_declarations_rejected.d(39):        no parameter named `first`
laser-d/named_arguments_declarations_rejected.d(24):        `named_arguments_declarations_rejected.unnamedPrototype(int, int)` declared here
---
*/

// Only the names of the declaration a call resolves to can be used.

import named_argument_capi;

// A D prototype without parameter names accepts only positional arguments.
int unnamedPrototype(int, int);

int definitionNamesNotVisible()
{
    // `a` and `b` are the C definition's names, which are not visible here.
    return named_capi_subtract(a: 5, b: 1);
}

int namesOnUnnamedCPrototype()
{
    return named_capi_unnamed(x: 5, y: 1);
}

int namesOnUnnamedDPrototype()
{
    return unnamedPrototype(first: 5, second: 1);
}
