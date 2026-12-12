// TEST_MODE: runnable

// Overloaded assignment remains valid when it can have an effect: on an
// lvalue, when its result is used, and on a struct rvalue that has a mutable
// pointer field, because the operator may write through the pointer. See
// discarded_struct_rvalue_assignment_rejected.d for the rejected forms.

struct Counter
{
    int value;

    Counter opAssign(int newValue)
    {
        value = newValue;
        return this;
    }

    Counter opOpAssign(string op : "+")(int amount)
    {
        value += amount;
        return this;
    }

    Counter opUnary(string op : "++")()
    {
        ++value;
        return this;
    }
}

struct Writer
{
    int* target;

    void opAssign(int newValue)
    {
        *target = newValue;
    }
}

Counter makeCounter()
{
    return Counter(1);
}

Writer makeWriter(int* target)
{
    return Writer(target);
}

extern(C) int main()
{
    Counter local;
    local = 3;
    local += 2;
    ++local;
    if (local.value != 6)
        return 1;

    Counter result = (makeCounter() = 9);
    if (result.value != 9)
        return 2;

    int sink;
    makeWriter(&sink) = 7;
    if (sink != 7)
        return 3;

    return 0;
}
