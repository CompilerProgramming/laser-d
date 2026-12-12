/* C definitions for the functions declared in named_argument_capi.i. They use
   different parameter names, which callers of the header declarations never
   see. */

int named_capi_subtract(int a, int b)
{
    return a - b;
}

int named_capi_unnamed(int x, int y)
{
    return x - y;
}
