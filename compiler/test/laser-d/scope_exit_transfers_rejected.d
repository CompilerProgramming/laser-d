// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/scope_exit_transfers_rejected.d(29): Error: `return` statements cannot be in `scope(exit)` bodies
laser-d/scope_exit_transfers_rejected.d(40): Error: `return` statements cannot be in `scope(exit)` bodies
laser-d/scope_exit_transfers_rejected.d(50): Error: `break` is not allowed inside `scope(exit)` bodies
laser-d/scope_exit_transfers_rejected.d(58): Error: `continue` is not allowed inside `scope(exit)` bodies
laser-d/scope_exit_transfers_rejected.d(64): Error: cannot `goto` out of `scope(exit)` block
laser-d/scope_exit_transfers_rejected.d(74): Error: `goto case` is not allowed inside `scope(exit)` bodies
laser-d/scope_exit_transfers_rejected.d(92): Error: `goto case` is not allowed inside `scope(exit)` bodies
laser-d/scope_exit_transfers_rejected.d(110): Error: `goto default` is not allowed inside `scope(exit)` bodies
---
*/

// A `scope(exit)` body may not be left by `return`, `break`, `continue`, or
// any form of `goto`, as the D specification requires.
//
// The `goto case` and `goto default` cases are a Laser-D fix for an upstream
// DMD defect (accepted by DMD 2.112 to 2.114); see the LASER-D UPSTREAM FIX
// comment in compiler/src/dmd/statementsem.d. If upstream fixes it with
// different messages, update the expected output here.

int returnFromGuard()
{
    scope(exit)
    {
        return 1;
    }
    return 0;
}

int returnFromNestedGuard()
{
    scope(exit)
    {
        scope(exit)
        {
            return 2;
        }
    }
    return 0;
}

void breakFromGuard()
{
    foreach (value; 0 .. 3)
    {
        scope(exit) break;
    }
}

void continueFromGuard()
{
    foreach (value; 0 .. 3)
    {
        scope(exit) continue;
    }
}

void gotoLabelFromGuard()
{
    scope(exit) goto done;
done:
}

void gotoCaseFromGuard(int selector)
{
    switch (selector)
    {
        case 0:
        {
            scope(exit) goto case 1;
        }
        break;

        case 1:
            break;

        default:
            break;
    }
}

void gotoNextCaseFromGuard(int selector)
{
    switch (selector)
    {
        case 0:
        {
            scope(exit) goto case;
        }
        break;

        case 1:
            break;

        default:
            break;
    }
}

void gotoDefaultFromGuard(int selector)
{
    switch (selector)
    {
        case 0:
        {
            scope(exit) goto default;
        }
        break;

        default:
            break;
    }
}
