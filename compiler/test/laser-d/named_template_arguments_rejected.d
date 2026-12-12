// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/named_template_arguments_rejected.d(23): Error: found `:` when expecting `)` following template argument list
laser-d/named_template_arguments_rejected.d(23): Error: found `int` when expecting `;` following `return` statement
laser-d/named_template_arguments_rejected.d(23): Error: found `)` instead of statement
---
*/

// Named arguments apply to run-time argument lists only. As in D, template
// arguments cannot be named; the syntax is a parse error.

struct Pair(First, Second = int)
{
    First first;
    Second second;
}

Pair!int namedTemplateArgument()
{
    return Pair!(First: int)(1);
}
