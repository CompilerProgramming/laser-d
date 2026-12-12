/* Runtime counter used by default_arguments_accepted.d to show that a default
   argument is evaluated at each call site that omits it. */

static int default_argument_calls = 0;

int default_argument_next(void)
{
    default_argument_calls = default_argument_calls + 1;
    return default_argument_calls;
}
