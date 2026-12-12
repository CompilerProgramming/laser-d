// TEST_MODE: runnable

// Control flow that starts and ends inside a `scope(exit)` body is allowed:
// loops with `break` and `continue`, `goto` to a label in the body, a `switch`
// with `goto case` and `goto default`, and `return` inside a function literal.
// Only transfers that leave the body are rejected; see
// scope_exit_transfers_rejected.d.

struct Trace
{
    int[16] entries;
    int count;
}

void record(ref Trace trace, int identifier)
{
    trace.entries[trace.count] = identifier;
    ++trace.count;
}

void loopInsideGuard(ref Trace trace)
{
    scope(exit)
    {
        foreach (value; 0 .. 5)
        {
            if (value == 1)
                continue;
            if (value == 3)
                break;
            record(trace, value);
        }
    }
}

void gotoInsideGuard(ref Trace trace)
{
    scope(exit)
    {
        goto skip;
        record(trace, 99);
    skip:
        record(trace, 7);
    }
}

void switchInsideGuard(ref Trace trace, int selector)
{
    scope(exit)
    {
        switch (selector)
        {
            case 0:
                record(trace, 10);
                goto case 1;
            case 1:
                record(trace, 11);
                goto default;
            default:
                record(trace, 12);
                break;
        }
    }
}

// A guard inside an outer switch may contain its own switch with
// `goto case` and `goto default` that target the inner switch.
void innerSwitchWithinOuterSwitch(ref Trace trace, int outer, int inner)
{
    switch (outer)
    {
        case 0:
        {
            scope(exit)
            {
                switch (inner)
                {
                    case 0:
                        record(trace, 20);
                        goto case 1;
                    case 1:
                        record(trace, 21);
                        goto default;
                    default:
                        record(trace, 22);
                        break;
                }
            }
            record(trace, 1);
        }
        break;

        default:
            break;
    }
}

void returnInsideLiteral(ref Trace trace)
{
    scope(exit)
    {
        auto twice = (int value) { return value * 2; };
        record(trace, twice(15));
    }
}

bool matches(ref Trace trace, int[] expected)
{
    if (trace.count != expected.length)
        return false;
    foreach (index, value; expected)
    {
        if (trace.entries[index] != value)
            return false;
    }
    return true;
}

extern(C) int main()
{
    Trace loopTrace;
    loopInsideGuard(loopTrace);
    int[2] loopExpected = [0, 2];
    if (!matches(loopTrace, loopExpected[]))
        return 1;

    Trace gotoTrace;
    gotoInsideGuard(gotoTrace);
    int[1] gotoExpected = [7];
    if (!matches(gotoTrace, gotoExpected[]))
        return 2;

    Trace switchTrace;
    switchInsideGuard(switchTrace, 0);
    int[3] switchExpected = [10, 11, 12];
    if (!matches(switchTrace, switchExpected[]))
        return 3;

    Trace nestedTrace;
    innerSwitchWithinOuterSwitch(nestedTrace, 0, 0);
    int[4] nestedExpected = [1, 20, 21, 22];
    if (!matches(nestedTrace, nestedExpected[]))
        return 4;

    Trace literalTrace;
    returnInsideLiteral(literalTrace);
    int[1] literalExpected = [30];
    if (!matches(literalTrace, literalExpected[]))
        return 5;

    return 0;
}
