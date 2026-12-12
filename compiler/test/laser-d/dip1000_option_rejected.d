// TEST_MODE: fail_compilation
// REQUIRED_ARGS: -dip1000

/*
TEST_OUTPUT:
---
Error: `-dip1000` is not supported in Laser-D; language features cannot be changed by command-line switches
---
*/

// Legacy spelling of `-preview=dip1000`.

int libraryFunction()
{
    return 42;
}
