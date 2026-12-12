// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/discarded_struct_rvalue_assignment_rejected.d(60): Error: assignment to struct rvalue `makeCounter()` is discarded
laser-d/discarded_struct_rvalue_assignment_rejected.d(60):        if the assignment is needed to modify a global, call `opAssign` directly or use an lvalue
laser-d/discarded_struct_rvalue_assignment_rejected.d(65): Error: assignment to struct rvalue `makeCounter()` is discarded
laser-d/discarded_struct_rvalue_assignment_rejected.d(65):        if the assignment is needed to modify a global, call `opOpAssign` directly or use an lvalue
laser-d/discarded_struct_rvalue_assignment_rejected.d(70): Error: assignment to struct rvalue `makeCounter()` is discarded
laser-d/discarded_struct_rvalue_assignment_rejected.d(70):        if the assignment is needed to modify a global, call `opUnary` directly or use an lvalue
laser-d/discarded_struct_rvalue_assignment_rejected.d(75): Error: assignment to struct rvalue `makeCounter()` is discarded
laser-d/discarded_struct_rvalue_assignment_rejected.d(75):        if the assignment is needed to modify a global, call `opUnary` directly or use an lvalue
laser-d/discarded_struct_rvalue_assignment_rejected.d(80): Error: cannot modify expression `makeCounter()` because it is not an lvalue
---
*/

// Assigning to a struct rvalue through an overloaded operator and discarding
// the result has no effect, because the temporary is destroyed at once. This
// covers `opAssign`, `opOpAssign`, and `opUnary` for `++` and `--`.
//
// Upstream DMD 2.114 reports this only under `-edition=2024`; Laser-D always
// does. See the LASER-D comment in compiler/src/dmd/expressionsem.d
// (setOpOverloadAssign). A plain assignment to a struct rvalue without an
// overloaded operator is already an error in D.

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

    Counter opUnary(string op)()
    {
        static if (op == "++")
            ++value;
        else static if (op == "--")
            --value;
        return this;
    }
}

Counter makeCounter()
{
    return Counter(1);
}

void assignTemporary()
{
    makeCounter() = 5;
}

void addToTemporary()
{
    makeCounter() += 2;
}

void incrementTemporary()
{
    ++makeCounter();
}

void decrementTemporary()
{
    --makeCounter();
}

void plainAssignment()
{
    makeCounter() = Counter(3);
}
