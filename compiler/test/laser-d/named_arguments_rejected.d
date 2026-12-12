// TEST_MODE: fail_compilation

/*
TEST_OUTPUT:
---
laser-d/named_arguments_rejected.d(69): Error: function `subtract` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(69):        no parameter named `divisor`
laser-d/named_arguments_rejected.d(62):        `named_arguments_rejected.subtract(int minuend, int subtrahend)` declared here
laser-d/named_arguments_rejected.d(74): Error: function `subtract` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(74):        parameter `minuend` assigned twice
laser-d/named_arguments_rejected.d(62):        `named_arguments_rejected.subtract(int minuend, int subtrahend)` declared here
laser-d/named_arguments_rejected.d(79): Error: function `subtract` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(79):        argument `2` goes past end of parameter list
laser-d/named_arguments_rejected.d(62):        `named_arguments_rejected.subtract(int minuend, int subtrahend)` declared here
laser-d/named_arguments_rejected.d(85): Error: function pointer `pointer` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(85):        no parameter named `divisor`
laser-d/named_arguments_rejected.d(90): Error: `z` is not a member of `Point`
laser-d/named_arguments_rejected.d(95): Error: duplicate initializer for field `x`
laser-d/named_arguments_rejected.d(111): Error: delegate `literal` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(111):        no parameter named `divisor`
laser-d/named_arguments_rejected.d(117): Error: delegate `typed` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(117):        no parameter named `first`
laser-d/named_arguments_rejected.d(124): Error: delegate `method` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(124):        parameter `amount` assigned twice
laser-d/named_arguments_rejected.d(130): Error: delegate `unnamed` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(130):        no parameter named `first`
laser-d/named_arguments_rejected.d(148): Error: duplicate initializer for field `x`
laser-d/named_arguments_rejected.d(153): Error: trying to initialize past the last field `z` of `Triple`
laser-d/named_arguments_rejected.d(158): Error: duplicate initializer for field `y`
laser-d/named_arguments_rejected.d(163): Error: overlapping initialization for field `whole` and `half`
laser-d/named_arguments_rejected.d(169): Error: no property `subtract` for `10` of type `int`
laser-d/named_arguments_rejected.d(169):        the following error occured while looking for a UFCS match
laser-d/named_arguments_rejected.d(169): Error: function `subtract` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(169):        parameter `minuend` assigned twice
laser-d/named_arguments_rejected.d(62):        `named_arguments_rejected.subtract(int minuend, int subtrahend)` declared here
laser-d/named_arguments_rejected.d(174): Error: no property `subtract` for `10` of type `int`
laser-d/named_arguments_rejected.d(174):        the following error occured while looking for a UFCS match
laser-d/named_arguments_rejected.d(174): Error: function `subtract` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(174):        no parameter named `divisor`
laser-d/named_arguments_rejected.d(62):        `named_arguments_rejected.subtract(int minuend, int subtrahend)` declared here
laser-d/named_arguments_rejected.d(200): Error: `third` is not a member of `Pair`
laser-d/named_arguments_rejected.d(206): Error: function `named_arguments_rejected.Pair!(int, int).sum(int extra = 0, int scale = 1)` is not callable using argument types `(int)`
laser-d/named_arguments_rejected.d(206):        no parameter named `factor`
laser-d/named_arguments_rejected.d(211): Error: constructor `named_arguments_rejected.Box!int.this(int initial, int bonus)` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(211):        parameter `initial` assigned twice
laser-d/named_arguments_rejected.d(225): Error: function `named_arguments_rejected.Callable.opCall(int left, int right = 0)` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(225):        parameter `left` assigned twice
laser-d/named_arguments_rejected.d(254): Error: constructor `named_arguments_rejected.Swapped.this(int y, int z)` is not callable using argument types `(int, int)`
laser-d/named_arguments_rejected.d(254):        no parameter named `x`
laser-d/named_arguments_rejected.d(259): Error: overlapping initialization for field `whole` and `half`
laser-d/named_arguments_rejected.d(259):        `struct` initializers that contain anonymous unions must initialize only the first member of a `union`. All subsequent non-overlapping fields are default initialized
laser-d/named_arguments_rejected.d(264): Error: no named argument `value` allowed for basic type
---
*/

struct Point
{
    int x;
    int y;
}

int subtract(int minuend, int subtrahend)
{
    return minuend - subtrahend;
}

int unknownName()
{
    return subtract(divisor: 1, minuend: 2);
}

int duplicateName()
{
    return subtract(minuend: 1, minuend: 2);
}

int positionalPastEnd()
{
    return subtract(subtrahend: 1, 2);
}

int unknownPointerName()
{
    int function(int minuend, int subtrahend) pointer = &subtract;
    return pointer(divisor: 1, minuend: 2);
}

Point unknownField()
{
    return Point(z: 1);
}

Point duplicateField()
{
    return Point(x: 1, x: 2);
}

struct Account
{
    int balance;

    int adjusted(int amount, int scale)
    {
        return balance + amount * scale;
    }
}

int unknownDelegateLiteralName()
{
    auto literal = delegate int(int left, int right) => left - right;
    return literal(divisor: 1, left: 2);
}

int literalNameOnTypedDelegate()
{
    int delegate(int left, int right) typed = delegate int(int first, int second) => first - second;
    return typed(first: 1, second: 2);
}

int duplicateMethodDelegateName()
{
    Account account = Account(1);
    auto method = &account.adjusted;
    return method(amount: 1, amount: 2);
}

int nameOnUnnamedDelegateType()
{
    int delegate(int, int) unnamed = delegate int(int first, int second) => first - second;
    return unnamed(first: 1, second: 2);
}

struct Triple
{
    int x;
    int y = 7;
    int z = 9;
}

union Word
{
    int whole;
    short half;
}

Triple positionalThenSameNamedField()
{
    return Triple(1, x: 2);
}

Triple positionalPastLastField()
{
    return Triple(z: 1, 2);
}

Triple positionalAfterNamedOverlaps()
{
    return Triple(y: 2, x: 1, 5);
}

Word overlappingUnionFields()
{
    return Word(whole: 1, half: 2);
}

// UFCS: the receiver already binds the first parameter.
int ufcsReceiverNamedAgain()
{
    return 10.subtract(minuend: 3);
}

int ufcsUnknownName()
{
    return 10.subtract(divisor: 3);
}

struct Pair(First, Second = int)
{
    First first;
    Second second = Second.init;

    int sum(int extra = 0, int scale = 1)
    {
        return (cast(int) first + cast(int) second + extra) * scale;
    }
}

struct Box(T)
{
    T value;

    this(T initial, T bonus)
    {
        value = initial + bonus;
    }
}

Pair!int unknownTemplateStructField()
{
    return Pair!int(third: 1);
}

int unknownTemplateStructMethodName()
{
    Pair!int pair;
    return pair.sum(factor: 2);
}

Box!int duplicateTemplateConstructorName()
{
    return Box!int(initial: 1, initial: 2);
}

struct Callable
{
    int opCall(int left, int right = 0)
    {
        return left + right;
    }
}

int opCallNameAssignedTwice()
{
    Callable callable;
    return callable(1, left: 2);
}

struct Swapped
{
    int x;
    int y;

    this(int y, int z)
    {
        this.x = y;
        this.y = z;
    }
}

struct TaggedWord
{
    int tag;
    union
    {
        int whole;
        short half;
    }
}

// The constructor has no parameter named `x`, although the struct has a field
// named `x`.
Swapped constructorFieldName()
{
    return Swapped(x: 3, y: 4);
}

TaggedWord twoAnonymousUnionMembers()
{
    return TaggedWord(whole: 1, half: 2);
}

int namedScalarConstruction()
{
    return int(value: 1);
}
