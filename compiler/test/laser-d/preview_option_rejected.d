// TEST_MODE: fail_compilation
// REQUIRED_ARGS: -preview=tuples

/*
TEST_OUTPUT:
---
Error: `-preview` is not supported in Laser-D; language features cannot be changed by command-line switches
---
*/

// Upcoming language changes, such as `-preview=tuples`, cannot be enabled.

int libraryFunction()
{
    return 42;
}
