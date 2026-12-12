// TEST_MODE: fail_compilation
// REQUIRED_ARGS: -dip1008

/*
TEST_OUTPUT:
---
Error: `-dip1008` is not supported in Laser-D; language features cannot be changed by command-line switches
---
*/

// Legacy spelling of `-preview=dip1008`.

int libraryFunction()
{
    return 42;
}
