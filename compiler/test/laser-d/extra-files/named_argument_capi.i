/* C header-style declarations used by the named-argument ImportC tests. The
   parameter names here are the ones Laser-D callers may use. */

int named_capi_subtract(int minuend, int subtrahend);

/* A prototype without parameter names accepts only positional arguments. */
int named_capi_unnamed(int, int);

/* A definition visible through this module uses its own names. */
int named_capi_defined(int left, int right)
{
    return left - right;
}
