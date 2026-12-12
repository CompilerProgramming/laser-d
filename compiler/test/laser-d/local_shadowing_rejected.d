// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/local_shadowing_rejected.d(86): Error: variable `value` is shadowing variable `local_shadowing_rejected.nestedBlock.value`
laser-d/local_shadowing_rejected.d(84):        declared here
laser-d/local_shadowing_rejected.d(92): Error: variable `value` is shadowing variable `local_shadowing_rejected.parameter.value`
laser-d/local_shadowing_rejected.d(90):        declared here
laser-d/local_shadowing_rejected.d(101): Error: variable `value` is shadowing variable `local_shadowing_rejected.arrayForeachBody.value`
laser-d/local_shadowing_rejected.d(97):        declared here
laser-d/local_shadowing_rejected.d(110): Error: variable `value` is shadowing variable `local_shadowing_rejected.rangeForeachBody.value`
laser-d/local_shadowing_rejected.d(107):        declared here
laser-d/local_shadowing_rejected.d(119): Error: variable `value` is shadowing variable `local_shadowing_rejected.sequenceForeachBody.value`
laser-d/local_shadowing_rejected.d(116):        declared here
laser-d/local_shadowing_rejected.d(119): Error: variable `value` is shadowing variable `local_shadowing_rejected.sequenceForeachBody.value`
laser-d/local_shadowing_rejected.d(116):        declared here
laser-d/local_shadowing_rejected.d(129): Error: variable `value` is shadowing variable `local_shadowing_rejected.staticForeachBody.value`
laser-d/local_shadowing_rejected.d(125):        declared here
laser-d/local_shadowing_rejected.d(129): Error: variable `value` is shadowing variable `local_shadowing_rejected.staticForeachBody.value`
laser-d/local_shadowing_rejected.d(125):        declared here
laser-d/local_shadowing_rejected.d(138): Error: variable `item` is shadowing variable `local_shadowing_rejected.foreachVariable.item`
laser-d/local_shadowing_rejected.d(136):        declared here
laser-d/local_shadowing_rejected.d(147): Error: variable `index` is shadowing variable `local_shadowing_rejected.foreachIndex.index`
laser-d/local_shadowing_rejected.d(145):        declared here
laser-d/local_shadowing_rejected.d(155): Error: variable `index` is shadowing variable `local_shadowing_rejected.numericRangeVariable.index`
laser-d/local_shadowing_rejected.d(154):        declared here
laser-d/local_shadowing_rejected.d(163): Error: variable `item` is shadowing variable `local_shadowing_rejected.foreachParameter.item`
laser-d/local_shadowing_rejected.d(160):        declared here
laser-d/local_shadowing_rejected.d(173): Error: variable `item` is shadowing variable `local_shadowing_rejected.nestedForeach.item`
laser-d/local_shadowing_rejected.d(171):        declared here
laser-d/local_shadowing_rejected.d(182): Error: declaration `local_shadowing_rejected.duplicateForeachName.item` is already defined
laser-d/local_shadowing_rejected.d(182):        `variable` `item` is defined here
laser-d/local_shadowing_rejected.d(190): Error: variable `counter` is shadowing variable `local_shadowing_rejected.forInitializer.counter`
laser-d/local_shadowing_rejected.d(189):        declared here
laser-d/local_shadowing_rejected.d(200): Error: variable `value` is shadowing variable `local_shadowing_rejected.forBody.value`
laser-d/local_shadowing_rejected.d(197):        declared here
laser-d/local_shadowing_rejected.d(209): Error: variable `value` is shadowing variable `local_shadowing_rejected.whileBody.value`
laser-d/local_shadowing_rejected.d(206):        declared here
laser-d/local_shadowing_rejected.d(219): Error: variable `value` is shadowing variable `local_shadowing_rejected.scopeExitBody.value`
laser-d/local_shadowing_rejected.d(216):        declared here
laser-d/local_shadowing_rejected.d(230): Error: variable `value` is shadowing variable `local_shadowing_rejected.switchCaseBlock.value`
laser-d/local_shadowing_rejected.d(225):        declared here
laser-d/local_shadowing_rejected.d(245): Error: with symbol `local_shadowing_rejected.Holder.value` is shadowing local symbol `local_shadowing_rejected.withMember.value`
---
*/

// A local declaration cannot shadow a parameter or another local of the same
// function declared in an enclosing scope. This covers nested blocks, every
// `foreach` form, loop variables, `scope(exit)` and `switch` bodies, and
// `with` members. DMD 2.114 made the last remaining case, a variable in an
// `opApply` loop body, an error too; Laser-D rejects `opApply` iteration, so
// that case cannot arise.

alias Sequence(T...) = T;

struct Counter
{
    int position;

    bool empty()
    {
        return position >= 2;
    }

    int front()
    {
        return position;
    }

    void popFront()
    {
        ++position;
    }
}

struct Holder
{
    int value;
}

void nestedBlock()
{
    int value;
    {
        int value;
    }
}

void parameter(int value)
{
    int value;
}

void arrayForeachBody()
{
    int value;
    int[2] items;
    foreach (item; items)
    {
        int value;
    }
}

void rangeForeachBody()
{
    int value;
    foreach (item; Counter())
    {
        int value;
    }
}

void sequenceForeachBody()
{
    int value;
    foreach (item; Sequence!(1, 2))
    {
        int value;
    }
}

void staticForeachBody()
{
    int value;
    static foreach (item; 0 .. 2)
    {
        {
            int value;
        }
    }
}

void foreachVariable()
{
    int item;
    int[2] items;
    foreach (item; items)
    {
    }
}

void foreachIndex()
{
    int index;
    int[2] items;
    foreach (index, item; items)
    {
    }
}

void numericRangeVariable()
{
    int index;
    foreach (index; 0 .. 2)
    {
    }
}

void foreachParameter(int item)
{
    int[2] items;
    foreach (item; items)
    {
    }
}

void nestedForeach()
{
    int[2] items;
    foreach (item; items)
    {
        foreach (item; items)
        {
        }
    }
}

void duplicateForeachName()
{
    int[2] items;
    foreach (item, item; items)
    {
    }
}

void forInitializer()
{
    int counter;
    for (int counter = 0; counter < 2; ++counter)
    {
    }
}

void forBody()
{
    int value;
    for (int counter = 0; counter < 2; ++counter)
    {
        int value;
    }
}

void whileBody()
{
    int value;
    while (value < 1)
    {
        int value;
        break;
    }
}

void scopeExitBody()
{
    int value;
    scope(exit)
    {
        int value;
    }
}

void switchCaseBlock(int selector)
{
    int value;
    switch (selector)
    {
        case 0:
        {
            int value;
        }
        break;

        default:
            break;
    }
}

void withMember()
{
    int value;
    Holder holder;
    with (holder)
    {
        value++;
    }
}
