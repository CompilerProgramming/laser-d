// TEST_MODE: compilable

// Line endings inside a `q{...}` token string are normalized to LF, as they are
// for every other string literal, so the value does not depend on how the
// source file was saved. This file deliberately uses CRLF line endings and is
// marked `-text` in .gitattributes so git keeps them.

enum string twoLines = q{first
second};

static assert(twoLines == "first\nsecond");
static assert(twoLines.length == 12);

enum string wysiwyg = `first
second`;

static assert(twoLines == wysiwyg);
