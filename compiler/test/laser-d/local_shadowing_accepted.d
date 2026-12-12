// TEST_MODE: compilable

// A name may be reused when no declaration hides another local of the same
// function: in sibling scopes, in sibling loops, inside a function literal
// (a separate function), and as a struct field. See local_shadowing_rejected.d
// for the forms that are errors.

int siblingBlocks()
{
    int total;
    {
        int value = 1;
        total += value;
    }
    {
        int value = 2;
        total += value;
    }
    return total;
}

int siblingLoops()
{
    int[2] values = [1, 2];
    int total;
    foreach (index; 0 .. 2)
        total += values[index];
    foreach (index; 0 .. 2)
        total += values[index];
    for (int counter = 0; counter < 2; ++counter)
        total += counter;
    for (int counter = 0; counter < 2; ++counter)
        total += counter;
    return total;
}

int literalLocal()
{
    int value = 1;
    auto compute = () {
        int value = 2;
        return value;
    };
    return value + compute();
}

int fieldName()
{
    int value = 1;
    struct Holder
    {
        int value;
    }
    Holder holder = Holder(2);
    return value + holder.value;
}

static assert(siblingBlocks() == 3);
static assert(siblingLoops() == 8);
static assert(literalLocal() == 3);
static assert(fieldName() == 3);
