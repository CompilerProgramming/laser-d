// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/default_arguments_required_rejected.d(29): Error: function `middleDefault` is not callable using argument types `(int)`
laser-d/default_arguments_required_rejected.d(29):        missing argument for parameter #3: `int last`
laser-d/default_arguments_required_rejected.d(22):        `default_arguments_required_rejected.middleDefault(int first, int middle = 2, int last)` declared here
laser-d/default_arguments_required_rejected.d(34): Error: function `middleDefault` is not callable using argument types `(int, int)`
laser-d/default_arguments_required_rejected.d(34):        missing argument for parameter #3: `int last`
laser-d/default_arguments_required_rejected.d(22):        `default_arguments_required_rejected.middleDefault(int first, int middle = 2, int last)` declared here
laser-d/default_arguments_required_rejected.d(39): Error: function `middleDefault` is not callable using argument types `(int, int)`
laser-d/default_arguments_required_rejected.d(39):        missing argument for parameter #3: `int last`
laser-d/default_arguments_required_rejected.d(22):        `default_arguments_required_rejected.middleDefault(int first, int middle = 2, int last)` declared here
---
*/

// A required parameter may follow a defaulted one, but it must always be
// supplied: omitting it is an error whether the defaulted parameter is
// omitted, supplied positionally, or supplied by name.

int middleDefault(int first, int middle = 2, int last)
{
    return first * 100 + middle * 10 + last;
}

int requiredOmitted()
{
    return middleDefault(1);
}

int requiredOmittedPositionally()
{
    return middleDefault(1, 3);
}

int requiredOmittedNamed()
{
    return middleDefault(1, middle: 3);
}
