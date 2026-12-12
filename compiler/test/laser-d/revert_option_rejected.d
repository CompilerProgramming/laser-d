// TEST_MODE: fail_compilation
// REQUIRED_ARGS: -revert=dip1000

/*
TEST_OUTPUT:
---
Error: `-revert` is not supported in Laser-D; language features cannot be changed by command-line switches
---
*/

// Settled language changes, such as DIP1000, cannot be reverted.

int libraryFunction()
{
    return 42;
}
