// TEST_MODE: fail_compilation
// REQUIRED_ARGS: -transition=dtorfields

/*
TEST_OUTPUT:
---
Error: `-transition` is not supported in Laser-D; language features cannot be changed by command-line switches
---
*/

// Legacy transition switches can change language behavior and are rejected.

int libraryFunction()
{
    return 42;
}
