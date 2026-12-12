// TEST_MODE: runnable

// Named arguments in calls, struct and union literals (including mixed
// positional and named fields), constructors, function
// literals, delegate literals, delegates, function pointers, UFCS calls,
// template structs, operator-overload methods, and template argument
// deduction.

struct Point
{
    int x;
    int y = 7;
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

struct Tagged
{
    Triple inner;
    int tag;
}

// Mixed positional and named fields work in a compile-time literal too.
enum Triple compileTimeTriple = Triple(1, z: 3);
static assert(compileTimeTriple.x == 1 && compileTimeTriple.y == 7 && compileTimeTriple.z == 3);

struct Meter
{
    int value;
}

int measured(Meter meter, int factor = 1, int offset = 0)
{
    return meter.value * factor + offset;
}

// UFCS with named arguments also works during compile-time execution.
enum compileTimeUfcs = 10.subtract(subtrahend: 1);
static assert(compileTimeUfcs == 9);

struct Pair(First, Second = int)
{
    First first;
    Second second = Second.init;

    int sum(int extra = 0, int scale = 1)
    {
        return (cast(int) first + cast(int) second + extra) * scale;
    }

    int mixed(Value)(Value value, int scale = 1)
    {
        return cast(int) value * scale + cast(int) first;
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

int pairTotal(T)(Pair!T pair, int scale = 1)
{
    return (cast(int) pair.first + cast(int) pair.second) * scale;
}

// A template struct literal with named fields works at compile time too.
enum Pair!int compileTimePair = Pair!int(second: 2, first: 1);
static assert(compileTimePair.first == 1 && compileTimePair.second == 2);

// Operator hooks with extra defaulted parameters. Operator syntax passes only
// the operands, so those parameters are reachable only through direct calls.
struct Vector
{
    int x;

    Vector opBinary(string op)(Vector rhs, int scale = 1)
    {
        return Vector((x + rhs.x) * scale);
    }

    void opOpAssign(string op)(Vector rhs, int scale = 1)
    {
        x += rhs.x * scale;
    }

    int opCall(int left, int right = 0)
    {
        return x + left * 10 + right;
    }

    int opIndex(int row, int column)
    {
        return row * 10 + column;
    }

    int opDispatch(string name)(int amount, int scale = 1)
    {
        return amount * scale;
    }
}

// Overloads may differ only in parameter names; a named argument selects
// the overload that has a parameter with that name.
int area(int width, int height)
{
    return 1;
}

int area(int radius)
{
    return 2;
}

// A constructor matches its parameter names, not the struct's field names.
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

// A struct with an anonymous union may name one union member.
struct TaggedWord
{
    int tag;
    union
    {
        int whole;
        short half;
    }
}

// Fixed parameters of a C variadic function may be named; the variadic values
// follow the last fixed parameter positionally.
extern(C) int sprintf(char* buffer, const(char)* format, ...);

struct Account
{
    int balance;

    int adjusted(int amount, int scale)
    {
        return balance + amount * scale;
    }
}

// Names come from the delegate parameter's type.
int applyDelegate(int delegate(int left, int right) operation)
{
    return operation(right: 1, left: 5);
}

struct Scaled
{
    int value;

    this(int base, int offset)
    {
        value = base * 10 + offset;
    }
}

int subtract(int minuend, int subtrahend)
{
    return minuend - subtrahend;
}

int digits(int hundreds, int tens = 2, int units = 3)
{
    return hundreds * 100 + tens * 10 + units;
}

int store(ref int target, int value)
{
    target = value;
    return value;
}

extern(C) int cSubtract(int minuend, int subtrahend)
{
    return minuend - subtrahend;
}

// Skipped parameters use their template defaults for deduction.
int deduced(First = int, Second = int)(First first = First.init, Second second = Second.init)
{
    return cast(int) first + cast(int) second;
}

// A named argument may follow variadic template arguments.
int counted(Values...)(Values values, int scale = 1)
{
    return cast(int) Values.length * scale;
}

enum compileTime = subtract(subtrahend: 1, minuend: 10);
static assert(compileTime == 9);
static assert(digits(1, units: 9) == 129);

extern(C) int main()
{
    if (subtract(subtrahend: 3, minuend: 10) != 7)
        return 1;
    if (subtract(10, subtrahend: 4) != 6)
        return 2;
    if (digits(1, units: 9) != 129)
        return 3;
    if (digits(tens: 5, hundreds: 4) != 453)
        return 4;
    if (cSubtract(subtrahend: 1, minuend: 5) != 4)
        return 5;

    int stored;
    store(value: 4, target: stored);
    if (stored != 4)
        return 6;

    if (deduced(second: 5) != 5)
        return 7;
    if (deduced(second: 2.5) != 2)
        return 8;
    if (counted(1, 2, 3, scale: 2) != 6)
        return 9;

    Point reordered = Point(y: 2, x: 1);
    if (reordered.x != 1 || reordered.y != 2)
        return 10;
    Point defaulted = Point(x: 5);
    if (defaulted.x != 5 || defaulted.y != 7)
        return 11;

    Scaled scaled = Scaled(offset: 2, base: 1);
    if (scaled.value != 12)
        return 12;

    auto literal = (int left, int right) => left - right;
    if (literal(right: 1, left: 3) != 2)
        return 13;

    int function(int minuend, int subtrahend) pointer = &subtract;
    if (pointer(subtrahend: 2, minuend: 9) != 7)
        return 14;

    auto delegateLiteral = delegate int(int left, int right) => left - right;
    if (delegateLiteral(right: 1, left: 3) != 2)
        return 15;

    auto delegateBlock = delegate int(int left, int right) { return left - right; };
    if (delegateBlock(right: 4, left: 10) != 6)
        return 16;

    // A typed delegate uses the names in its type, not the literal's names.
    int delegate(int left, int right) typedDelegate = delegate int(int first, int second) => first * 10 + second;
    if (typedDelegate(right: 2, left: 1) != 12)
        return 17;

    if (applyDelegate(delegate int(int first, int second) => first - second) != 4)
        return 18;

    Account account = Account(100);
    auto method = &account.adjusted;
    if (method(scale: 2, amount: 3) != 106)
        return 19;

    // Struct literals mixing positional and named fields: a positional value
    // initializes the field after the previously initialized one.
    Triple positionalThenNamed = Triple(1, z: 3);
    if (positionalThenNamed.x != 1 || positionalThenNamed.y != 7 || positionalThenNamed.z != 3)
        return 20;
    Triple namedThenPositional = Triple(y: 2, 3);
    if (namedThenPositional.x != 0 || namedThenPositional.y != 2 || namedThenPositional.z != 3)
        return 21;
    Triple positionalPairThenNamed = Triple(1, 2, z: 6);
    if (positionalPairThenNamed.x != 1 || positionalPairThenNamed.y != 2 || positionalPairThenNamed.z != 6)
        return 22;
    Triple namedOnly = Triple(z: 1);
    if (namedOnly.x != 0 || namedOnly.y != 7 || namedOnly.z != 1)
        return 23;

    Word word = Word(half: 3);
    if (word.half != 3)
        return 24;

    Tagged tagged = Tagged(Triple(x: 1), tag: 2);
    if (tagged.inner.x != 1 || tagged.inner.y != 7 || tagged.tag != 2)
        return 25;

    // UFCS: the receiver binds to the first parameter and the remaining
    // arguments may be named.
    if (10.subtract(subtrahend: 3) != 7)
        return 26;
    if (1.digits(units: 9) != 129)
        return 27;
    if (4.digits(units: 0, tens: 5) != 450)
        return 28;

    Meter meter = Meter(3);
    if (meter.measured(offset: 1) != 4)
        return 29;
    if (meter.measured(offset: 1, factor: 2) != 7)
        return 30;
    if (Meter(2).measured(factor: 5) != 10)
        return 31;

    if (1.deduced(second: 5) != 6)
        return 32;
    if (1.counted(2, scale: 3) != 6)
        return 33;

    // Template structs: literals, constructors, methods, member templates,
    // and functions taking a template struct.
    Pair!int pair = Pair!int(second: 2, first: 1);
    if (pair.first != 1 || pair.second != 2)
        return 34;
    Pair!(int, long) mixedPair = Pair!(int, long)(3, second: 4);
    if (mixedPair.first != 3 || mixedPair.second != 4)
        return 35;
    auto defaultedPair = Pair!int(first: 5);
    if (defaultedPair.first != 5 || defaultedPair.second != 0)
        return 36;

    if (pair.sum(scale: 2) != 6)
        return 37;
    if (pair.sum(scale: 2, extra: 1) != 8)
        return 38;
    if (pair.mixed(scale: 3, value: 2) != 7)
        return 39;
    if (pair.mixed!long(value: 2) != 3)
        return 40;

    Box!int box = Box!int(bonus: 1, initial: 10);
    if (box.value != 11)
        return 41;

    if (pairTotal(scale: 2, pair: pair) != 6)
        return 42;
    if (pair.pairTotal(scale: 3) != 9)
        return 43;

    // Operator overloads: operator syntax takes no names and uses the
    // defaults; opCall, opDispatch, and direct operator-method calls are
    // ordinary calls and accept named arguments.
    Vector one = Vector(1);
    Vector two = Vector(2);
    if ((one + two).x != 3)
        return 44;
    if (one.opBinary!"+"(scale: 2, rhs: two).x != 6)
        return 45;
    if (one(right: 5, left: 1) != 16)
        return 46;
    if (one.opIndex(column: 2, row: 1) != 12)
        return 47;
    if (one[1, 2] != 12)
        return 48;
    if (one.anything(scale: 2, amount: 4) != 8)
        return 49;

    Vector accumulator = Vector(1);
    accumulator += two;
    if (accumulator.x != 3)
        return 50;
    accumulator.opOpAssign!"+"(scale: 3, rhs: two);
    if (accumulator.x != 9)
        return 51;

    if (area(radius: 3) != 2)
        return 52;
    if (area(height: 1, width: 2) != 1)
        return 53;

    // `y: 3` binds constructor parameter `y`, which sets field `x`.
    Swapped swapped = Swapped(y: 3, 4);
    if (swapped.x != 3 || swapped.y != 4)
        return 54;

    TaggedWord taggedWord = TaggedWord(tag: 1, half: 2);
    if (taggedWord.tag != 1 || taggedWord.half != 2)
        return 55;

    char[16] text;
    int written = sprintf(buffer: text.ptr, format: "%d-%d", 4, 2);
    if (written != 3 || text[0] != '4' || text[1] != '-' || text[2] != '2')
        return 56;

    return 0;
}
