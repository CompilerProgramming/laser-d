// TEST_MODE: runnable
// EXTRA_SOURCES: extra-files/importc_construct_pragmas.i

// ImportC's `#pragma function_def(ignore, ...)` skips C function definitions so
// that Laser-D can supply them at link time, and `consider` stops skipping
// them. `#pragma function_decl` does the same for declarations. See
// extra-files/importc_construct_pragmas.i.

import importc_construct_pragmas;

// Replaces the ignored C definition, which would multiply by 1000.
extern(C) int scale(int x)
{
    return x * 3;
}

extern(C) int main()
{
    // scale(10) = 30 from Laser-D; limit keeps its C definition; twice(10) = 20.
    if (combined(10) != 50)
        return 1;
    // scale(50) = 150, clamped to 100 by the C limit.
    if (combined(50) != 200)
        return 2;
    return 0;
}
