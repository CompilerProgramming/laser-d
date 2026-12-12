// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/named_operator_arguments_rejected.d(26): Error: found `:` when expecting `,`
laser-d/named_operator_arguments_rejected.d(26): Error: found `:` when expecting `,`
---
*/

// Named arguments apply only to parenthesized call argument lists. Indexing
// uses its own argument list, which cannot name arguments; the syntax is a
// parse error.

struct Matrix
{
    int opIndex(int row, int column)
    {
        return row * 10 + column;
    }
}

int namedIndexArguments()
{
    Matrix matrix;
    return matrix[column: 2, row: 1];
}
