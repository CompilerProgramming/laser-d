// TEST_MODE: fail_compilation
// REQUIRED_ARGS: -dip25

/*
TEST_OUTPUT:
---
Error: `-dip25` is not supported in Laser-D; language features cannot be changed by command-line switches
---
*/

// Legacy spelling of `-preview=dip25`.

int libraryFunction()
{
    return 42;
}
