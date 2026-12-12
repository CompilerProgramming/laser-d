# Review notes

## Fixed-array initializer expressions

During the ordinary control-flow audit, `int[4] values = [1, 2, 3, 4];` was
rejected as a dynamic array literal. The arrays specification review confirmed
that context-typed literals should initialize fixed storage without allocation.
`FEATURE_STATUS.md` records the current blanket rejection as an implementation
defect. Positive conformance coverage should be added when that defect is fixed.

## Symbolic fixed-array dimensions

During the type-qualifier documentation validation, `enum n = 3; alias A =
int[n];` was rejected as an associative-array type. Literal dimensions and some
compound CTFE dimensions already work, but a manifest identifier is currently
misclassified before its value establishes a fixed-array dimension. The arrays
specification requires integral compile-time dimension expressions, so this is
an implementation defect. Positive coverage for manifest and other symbolic
dimensions should accompany the fix.

## ImportC variadic declarations

The variadic-function audit confirmed Laser-D-authored `extern(C)` variadic
definitions, function pointers, and calls. Adding a variadic prototype to the
minimal ImportC fixture, however, made ImportC request
`__importc_builtins.d`; that module is not present on the fixture's configured
import paths. The prototype was therefore removed from this change rather than
masking the dependency with a test-only stub. ImportC variadic declarations
need dedicated coverage when the minimal ImportC environment provides the
compiler's builtins module.

## Front-end conformance review (2026-07-23)

A full verification pass was made over the language front-end against the
documentation and the `compiler/test/laser-d` suite.

### Method

The `dmd.exe` at the repository root was stale: it predated `parse.d`,
`funcsem.d`, `expressionsem.d`, and `dsymbolsem.d`, and produced misleading
results (for example, `@disable void f();` compiled cleanly). The front-end was
rebuilt from current source with an unmodified host compiler
(`compiler/src/build.d` cannot be compiled by Laser-D itself, since it uses
`__gshared`, associative arrays, and `try`/`catch`). The official runner was
then used:

```console
dmd -i -run run.d laser-d HOST_DMD=<host-dmd>
```

All 190 tests pass. The harness was confirmed to validate diagnostics rather
than only exit codes by corrupting one expected message and observing an exact
message-and-line diff failure. Roughly forty additional probes were run
directly against the freshly built compiler.

### Conformance result

Implementation, tests, and the DESIGN/FEATURE_STATUS decisions agree. The
restrictions are implemented as explicit `Laser-D`-tagged parse and semantic
checks, independent of BetterC, and apply to all D source including imported
modules (the full druntime `object.d` is itself rejected, which is why a minimal
`object.d` is provided). ImportC (`.i`) input is correctly exempt via the
`filetype == FileType.c` guard: C mutable globals, `long double`, and C `const`
are accepted, while the same forms are rejected in Laser-D source. The
mutable-static-storage rule is precisely scoped — mutable locals, parameters,
`ref` parameters, instance fields, local fixed arrays, and heap pointers all
remain legal; only mutable global or static storage is rejected.

### Findings (no fixes applied)

1. **Fixed-array literal defect (functional, already tracked).** `int[4] x =
   [1, 2, 3, 4];` for a local or otherwise mutable array is rejected as a
   dynamic array literal, and `int[n]` with a manifest `n` is misclassified as
   an associative array. Both reproduce as recorded in the earlier notes above.
   One refinement: an `immutable` static array literal
   (`immutable int[4] v = [1, 2, 3, 4];`) does compile, so the current
   FEATURE_STATUS wording ("the current frontend rejects context-typed
   literals") is broader than the actual behavior — the breakage is specific to
   non-immutable or local storage. `static_arrays_and_slices_accepted.d`
   sidesteps the defect with element-by-element assignment, so positive
   coverage of the literal form is still missing.

2. **DESIGN.md structural defect (documentation).** The `## Lexical analysis`
   heading is empty; its actual body and the mutable-static-storage paragraph
   are misplaced under `## Vector extensions`. There is no
   `## Mutable static storage` heading even though FEATURE_STATUS treats it as a
   first-class cross-cutting rule. This appears to be an editing accident.

3. **Hidden test coupling (fragile).**
   `importc_upstream_compilable_cimports2.i` imports `imports.cimports2a` and
   `imports.cimports2b`, which were not copied into `compiler/test/laser-d`. It
   passes only because its `REQUIRED_ARGS: -Icompilable` resolves to the
   upstream `compiler/test/compilable/imports/` fixtures still present in the
   tree. It would break silently if the upstream tests were pruned; the fixtures
   should be copied locally or the dependency documented.

4. **Grey areas silently accepted (untested).** `pragma(inline)`,
   `pragma(mangle)`, `debug`/`debug(x)`, `deprecated`, and `align` currently
   pass through with no decision and no test. This is consistent with their
   Undecided status in FEATURE_STATUS, but until decided they are not held to
   the "make consequential behavior visible" principle.

5. **Workflow hazard (not a repository defect).** The stale root `dmd.exe` is
   gitignored and will not ship, but it is what an unaware user would run and it
   silently yields wrong results. Rebuilding or removing it as part of the
   normal workflow avoids the trap. Relatedly, Laser-D is intentionally not
   self-hosting (it cannot compile `build.d`), which is consistent with the
   project goals but worth stating explicitly.

Overall the design-to-specification-to-test-to-implementation chain is
consistent and disciplined. The one genuinely misleading trap encountered was
the stale binary, which is a workspace artifact rather than a source problem.

## Compiler and library review (2026-07-27)

A second verification pass covering the front-end, the Markdown specification,
and the new CMake-built `library/` tree.

### Method

`laserd.exe` was newer than every compiler source file, so the stale-binary
hazard recorded in the previous review is resolved and no rebuild was required.
Everything below was run against that executable.

| Suite | Result |
| --- | --- |
| `compiler/test/laser-d`, 206 tests (previously 190) | all pass, exact message and line matching |
| CMake configure, build, `ctest` (7 tests), `package` | all pass, package produced |
| `spec-markdown` index coverage and local links | complete, no broken links |
| Packaged `laserd` plus `import/` and `lib/` compiling and running a program | runs correctly |

`tools/check_markdown_docs.py` could not be executed directly because Python is
not installed on the review machine (only the Windows Store stub is present).
Its index, heading, front-matter, and link checks were reimplemented to run the
equivalent validation.

### Resolved since the previous review

Both implementation defects are fixed, and the intended distinction is
preserved: `int[4] v = [1, 2, 3, 4];` and `enum n = 3; int[n] a;` are now
accepted, while `int[] d = [1, 2, 3];` is still rejected as a dynamic array
literal. The compiler is now named `laserd` to distinguish it from the
bootstrap `dmd`, `-m32` and `-m32mscoff` are rejected, and every library module
has at least one CTest.

Two language changes landed consistently. `const` is now a restricted
qualifier — `const` data and parameters are accepted while postfix `const`
member-function qualifiers are rejected — and DESIGN.md describes exactly that
boundary. The reversal of C++ interoperability, from supported free functions to
wholesale rejection of `extern(C++)`, is propagated across DESIGN.md,
FEATURE_STATUS.md, the removed Markdown chapter, and the tests. The library's
own Laser-D sources contain no rejected constructs.

### Findings (no fixes applied)

1. **Some documented rejections are runtime-gated rather than language-gated.**
   `spec-markdown/d-compatibility.md` lists `.reserve` and implicit-result array
   operations alongside `.dup`, `.idup`, and `.capacity` as unavailable, but only
   the latter three are enforced in the front end. Appending a `reserve`
   declaration to `object.d` re-enables it, whereas `.dup` remains rejected
   regardless of the runtime. `.sort` and `c[] = a[] + b[];` behave the same way
   and surface upstream diagnostics rather than Laser-D decisions: `.sort`
   suggests importing `std.algorithm`, which does not exist in Laser-D, and array
   operations report an undefined `_arrayOp` identifier. This conflicts with the
   maintenance rule that a language decision must not be inferred from current
   implementation behavior, and these forms should either gain explicit
   front-end checks or be reclassified as runtime-dependent rather than decided.

   **Response (2026-07-27): resolved with the boundaries separated.**
   `.dup`, `.idup`, and `.capacity` remain compiler-recognized properties with
   explicit front-end rejection. D's `object.reserve` is instead a GC-backed
   runtime function reached through UFCS; the compatibility specification,
   DESIGN.md, and FEATURE_STATUS.md now describe that standard facility as
   omitted while preserving user-defined, non-GC `reserve` functions.

   A genuinely implicit-result expression such as `return a[] + b[];` was
   already rejected by the front end and now has a dedicated conformance test.
   The destination-backed `c[] = a[] + b[];` form need not allocate and remains
   the distinct Undecided “Vectorized array expressions” entry in
   FEATURE_STATUS.md; its current dependency on `object._arrayOp` is not treated
   as a rejection. `.sort` is likewise an ordinary UFCS/library call rather
   than a reserved array property. User-defined implementations remain valid,
   and the compiler no longer suggests importing the unavailable
   `std.algorithm` module when lookup fails.

2. **DESIGN.md structure has degraded further.** The empty `## Lexical analysis`
   heading and its orphaned body under `## Vector extensions` are unchanged from
   the previous review. In addition, `## Expressions` is now the final level-two
   heading in the file, so `### Modules`, `### C standard library bindings`,
   `### Synchronization`, and `### Specification organization` are all nested
   beneath it. The new library sections were appended at the wrong heading level.

   **Response (2026-07-27): resolved.** The lexical-analysis text now appears
   directly beneath its heading, mutable static storage and native threading
   have their own section, and every major topic following Expressions has
   been restored to level two. The document hierarchy no longer nests modules,
   libraries, synchronization, or specification organization beneath
   Expressions.

3. **The feature ledger covers the library inconsistently.** `core.stdc`,
   `std.traits`, and `laserd.hash` have FEATURE_STATUS rows, while
   `laserd.memory`, `laserd.thread`, `laserd.system`, and the
   `laserd.foundation` modules do not, although all of them are documented in
   DESIGN.md and `library/README.md`. The boundary between language ledger and
   library documentation should be drawn deliberately in one direction.

   **Response (2026-07-27): resolved.** FEATURE_STATUS.md deliberately covers
   the shipped public library as well as language features. It now has rows for
   `laserd.memory`, the reviewed `laserd.foundation` utility and lifecycle
   subset, `laserd.thread`, and `laserd.system`, with their ownership and scope
   boundaries and corresponding integration tests.

4. **Concurrency ships without a documented memory model.** The library now
   provides threads, mutexes, and condition variables, but the language rejects
   `shared`, offers no atomics, and forbids mutable static storage.
   FEATURE_STATUS still justifies the `shared` rejection on the grounds that C
   threading and atomics remain reachable through ImportC, which no longer
   describes the situation: `laserd.thread` is `extern(C)` Laser-D, not ImportC.
   `library/test/thread_sync.d` shares a struct of plain `int` fields between
   threads through a stack pointer. This is safe in practice because nsync's
   opaque `extern(C)` calls act as compiler barriers, but no document states
   that, and there is no guidance for programs that have threads without
   `shared`, atomics, or mutable statics.

   **Response (2026-07-27): resolved.** `laserd.thread`, DESIGN.md, and
   `library/README.md` now define the library synchronization contract.
   Successful exclusive and reader mutex acquisitions have acquire semantics,
   and releases have release semantics; a release happens before a later
   successful acquisition of the same mutex. Condition waits release and
   reacquire the mutex with those semantics, while signal and broadcast only
   wake waiters and do not independently publish unprotected data. Thread start
   publishes initialized argument data to the callback, and a completed join
   makes the callback's preceding writes visible to the joining thread.
   Programs must protect every conflicting concurrent access with these
   mutexes or another explicitly reviewed foreign synchronization API.

   FEATURE_STATUS.md remains correct as a language-feature ledger:
   `shared`, `__gshared`, `synchronized`, and language-level atomics remain
   rejected. The documented guarantees belong to the `laserd.thread` foreign
   library facade and do not reintroduce D language-level threading support.

5. **The Markdown check is weaker than DESIGN.md claims.**
   `check_markdown_docs.py` validates front matter only when it is present, so
   chapters without it are skipped silently. Ten of the twenty-two chapters
   (`arrays`, `attribute`, `const3`, `d-compatibility`, `declaration`, `enum`,
   `function`, `module`, `struct`, and `type`) currently have none, so the stated
   verification of chapter metadata applies only to the twelve already
   converted, and nothing reports a chapter that was missed.

   **Response (2026-07-27): resolved.** All ten chapters now have `title`,
   `status`, and `source` front matter consistent with their current feature
   classifications. `check_markdown_docs.py` now reports missing front matter
   as an error instead of conditionally validating metadata only when present.

6. **Windows packaging omits a link requirement.** The packaged
   `laserd_rpmalloc.lib` depends on `advapi32.lib` for `OpenProcessToken`,
   `AdjustTokenPrivileges`, and `LookupPrivilegeValueA`. The CMake build supplies
   this, but a program linked directly against the package with `laserd` fails
   with three unresolved externals until `advapi32.lib` is added. The
   requirement is not documented for consumers who do not use CMake.

   **Response (2026-07-27): resolved.** README.md and `library/README.md` now
   show that direct Windows links using `laserd_rpmalloc.lib` must also include
   `advapi32.lib`. They note that the dependency also applies through
   `laserd.hash` and Foundation, document Foundation's additional `user32.lib`
   and `shell32.lib` requirements, and distinguish direct invocation from the
   repository CMake build that propagates the platform libraries automatically.

7. **Carried forward from the previous review.**
   `importc_upstream_compilable_cimports2.i` still resolves its fixtures from the
   upstream `compiler/test/compilable/imports/` directory through
   `-Icompilable`. The grey areas `pragma(inline)`, `pragma(mangle)`, `debug`,
   `deprecated`, and `align` remain silently accepted, though bookkeeping
   improved with an explicit undecided entry for statement pragmas. The `dist/`
   directory holds a stale extracted package; like the earlier stale binary it is
   gitignored and is a workspace artifact rather than a repository defect.

   **Response (2026-07-27): resolved.**
   `importc_upstream_compilable_cimports2.i` now resolves byte-identical
   `cimports2a.i` and `cimports2b.i` fixtures from
   `compiler/test/laser-d/extra-files/imports` and no longer uses the upstream
   `compilable/imports` tree. FEATURE_STATUS.md already tracked `debug`,
   `deprecated`, and `align` independently; it now also has distinct Undecided
   entries for `pragma(inline)` and `pragma(mangle)`. DESIGN.md states that
   parser acceptance of these pragma families is not normative.

   The ignored stale extracted package and CPack staging directories were
   removed from `dist/`. The generated ZIP archive was retained; the deleted
   directories can be recreated by running the package target.

### Assessment

The project is in materially better shape than at the previous review: both
recorded defects are fixed, the conformance suite has grown, and the CMake
library with its vendored C dependencies builds, tests, packages, and runs
end to end. The C++ removal and the `const` addition both demonstrate the
documentation, specification, test, and implementation chain working as
intended.

Finding 1 is the substantive one. The boundary between constructs Laser-D
rejects and constructs the minimal runtime merely fails to provide is currently
blurred in the compatibility document, which is precisely the accidental
guarantee the project's robustness principle warns against. Finding 4 is the
strategic one: the library has outgrown the language's concurrency rationale,
and the documentation has not yet caught up.

## Lifetime annotations on member functions

Found while implementing `laserd.result`, whose pointer accessors return
pointers into the receiver and therefore needed a documented lifetime contract.

Laser-D rejects `return` and `scope` as parameter storage annotations, and
DESIGN.md describes this as removing lifetime annotations from function
boundaries. Both annotations are still accepted in the member-function
attribute position, where they apply to the implicit `this` reference:

```d
int* f(return int* p);                            // rejected
struct S { int* p() return { return &v; } }       // accepted
struct S { int* p() scope  { return &v; } }       // accepted
```

A `return` annotation on a free function is rejected, but by an upstream
diagnostic reporting that the function has no `this` for `return` to apply to,
rather than by a Laser-D decision.

These annotations are not inert. They are load-bearing, and they are currently
the only lifetime checking the language performs. With an ordinary struct, a
pointer derived from `this` may escape the receiver's lifetime with no
diagnostic; adding `return` to the method causes the escape to be reported:

```d
struct S { int v; int* p() { return &v; } }
int* escape() { S s; return s.p(); }   // accepted, returns a dangling pointer

struct S { int v; int* p() return { return &v; } }
int* escape() { S s; return s.p(); }   // "escapes a reference to local variable"
```

The annotation is also inferred for templated member functions, so a template
receives the checking without spelling it. `laserd.result` relies on that
inference: its `ptr`, `value`, and `error` accessors are diagnosed when a
returned pointer outlives its `Optional` or `Result`, even though the module
does not write `return`. An equivalent non-templated container would silently
permit the same dangling pointer.

Two documentation statements are therefore inaccurate as written. Lifetime
annotations have not been removed from function boundaries, only from parameter
lists; and the claim that Laser-D provides no compiler-checked lifetime
guarantee understates what the frontend actually does. The practical effect is
that identical container code is checked or unchecked depending on whether it
happens to be a template.

This is an unclassified surface rather than a defect: nothing is unsound, and
the checking is a safety improvement. It has no FEATURE_STATUS entry, no
specification wording, and no test. The decision to make is whether the
member-function forms are retained as Laser-D's one supported lifetime
annotation, and documented and tested accordingly, or rejected for consistency
with the parameter rule at the cost of losing the only escape checking
available. Retaining them appears preferable, since library types which hand out
interior pointers depend on that diagnosis.

**Response (2026-07-28): resolved with inference and without qualifier
syntax.** Laser-D now rejects postfix `return` and `scope` member-function
qualifiers as well as the existing parameter forms. The frontend's inferred
receiver relationship for templated aggregates remains active, so
`laserd.result` continues to receive the escape diagnostic without adding
qualifiers to `result.d`. `receiver_lifetime_qualifiers_rejected.d` fixes the
source-language restriction and `receiver_lifetime_inference.d` proves that a
pointer returned by a template method cannot escape its local receiver.
DESIGN.md, FEATURE_STATUS.md, and the function and compatibility specifications
now describe this as a narrow inference guarantee rather than general lifetime
or memory-safety checking. Equivalent non-template methods remain outside that
guarantee.

## Memory facade and rpmalloc module rename review (2026-07-29)

The rpmalloc binding rename and the new `laserd.memory` facade were reviewed
from the working tree. The renamed low-level binding, its integration test, and
the hash-table consumer compile successfully in focused checks.

1. **The facade compilation findings are resolved.** `laserd.memory` now
   imports `size_t` and the public `laserd.rpmalloc` allocation functions. A focused
   compilation of the facade succeeds. The `alloc` operation's
   zero-initialization is deliberate.

2. **Allocator-table validation is resolved by mandatory assertions.** The
   constructor now asserts that all four callbacks are either present or null.
   Methods dispatch on the callbacks rather than `ctx`, so a custom allocator
   may use a null context without falling back to rpmalloc. The all-or-none
   rule prevents unsafe mixing of allocator families.

3. **Memory-facade integration coverage is present.** The renamed
   `library/test/rpmalloc.d` covers the low-level binding, while the separate
   `library/test/memory.d` covers default zero-initialized allocation and
   custom callbacks with a null context. Invalid partial tables are rejected by
   the constructor's mandatory assertion.

4. **The public-boundary documentation is corrected.** `DESIGN.md`,
   `FEATURE_STATUS.md`, and `library/README.md` now place the reviewed native
   binding and hash heap type under `laserd.rpmalloc` and separately document
   and classify the generic `laserd.memory.Arena`.

## Mandatory native assertion review (2026-07-30)

Runtime assertions were reviewed from parser acceptance through frontend option
reconciliation and the existing BetterC backend lowering.

1. Runtime `assert`, message forms, `assert(0)`, and assertions in
   CTFE-capable functions are accepted. CTFE evaluates assertions which are
   reached during compile-time execution.

2. After all command-line options are reconciled, Laser-D unconditionally sets
   assertion checking on and selects the C failure action. Consequently,
   `-release`, `-check=assert=off`, and `-checkaction` cannot remove assertions
   or redirect their failure path.

3. The backend's existing BetterC lowering calls the target C runtime
   assertion-failure entry point directly. It does not depend on druntime or
   the C `assert` macro, so `NDEBUG` does not affect the language check.

4. Runnable compiler tests exercise ordinary assertions, message forms,
   `assert(0)` compilation, CTFE use, single evaluation, and survival under
   release and attempted check/check-action overrides.

## Package feature review (2026-08-07)

Package modules and package visibility were reviewed independently from source
lookup through semantic access checking. Both are compile-time facilities and
fit Laser-D without a garbage collector, runtime metadata, or backend changes.

1. **Package-module facades work, but required-name validation is defective.**
   Root and nested package modules import successfully and can provide stable
   facades through public imports. However, importing
   `invalid_package_feature/package.d` also succeeds when that file declares
   the unrelated name `wrong_package_name`. The intended rule requires the
   fully qualified name of the containing package, so FEATURE_STATUS records
   this as an implementation defect. A negative conformance test should land
   with the fix.

2. **Package visibility is supported.** An unqualified `package` declaration
   is available within its declaration's package and descendant packages.
   `package(name)` can widen that boundary to a named ancestor package. Access
   from an unrelated package is rejected, as is access from a sibling outside
   the default package boundary. Ordinary `private` declarations remain
   module-only.

3. **The decisions are now explicit.** Focused positive and negative tests
   cover facades, nested package modules, default and qualified package
   boundaries, descendants, siblings, unrelated packages, module-private
   declarations, and invalid qualified boundaries. `DESIGN.md`,
   `FEATURE_STATUS.md`, and the module and attribute specifications state the
   same intended rules. Only mismatched package-module names lack a committed
   negative test because the current frontend incorrectly accepts them.

## Private declaration review (2026-08-07)

General `private` declaration visibility was reviewed independently of private
imports and package visibility. It is a compile-time access rule with no runtime
or backend cost and is supported in Laser-D.

1. **The access boundary is the defining module.** Private module declarations
   and private aggregate fields, methods, templates, and constructors are
   available to code anywhere in the same module and unavailable from another
   module. Aggregate privacy is therefore not per-struct friendship.

2. **All declaration-list forms are supported.** `private` may modify a single
   declaration, a `{ ... }` declaration block, or the remainder of a module or
   aggregate declaration list through `private:`. It is not valid on a local
   variable, where the parser rejects it as a statement.

3. **Constructor privacy does not disable instances.** A private parameterized
   constructor prevents another module from invoking that overload and permits
   a factory function in the defining module. The struct remains default
   initializable and its `.init` value remains available. D permits a
   zero-argument struct constructor declaration only as `@disable this();`, and
   Laser-D rejects `@disable`; consequently private visibility cannot create a
   nonconstructible Laser-D value type.

4. **`public` remains separate.** This review does not classify explicit
   `public` declaration attributes. The former combined ledger entry has been
   split so private declarations can be supported without deciding that syntax.

## Fixed-region allocator WIP review (2026-08-08)

The initial `FixedRegionAllocator` implementation in `laserd.memory` was
reviewed as an incomplete bump-allocation primitive. No implementation fixes
were applied.

1. **The allocator does not compile.** `fixed_region_allocate` refers to bare
   `size` and `memory` identifiers instead of `allocator.size` and
   `allocator.memory`. The current compiler reports these at the remaining-size
   calculation, returned pointer calculation, and offset update.

2. **The cursor update uses the wrong size.** The intended update is the aligned
   offset plus `alloc_size`. Updating it by the whole region size would exhaust
   the allocator after the first allocation and can overflow after alignment
   padding.

3. **Bounds arithmetic can wrap.** `allocator.offset + alignment - 1` can
   overflow, and `allocator.size - offset` underflows when the aligned offset is
   beyond the region. Alignment must be validated before the bit-mask formula:
   it must be nonzero after defaulting and a power of two. Bounds should first
   establish `offset <= allocator.size`, then compare `alloc_size` with
   `allocator.size - offset`.

4. **Offset alignment alone does not align the returned address.** It works only
   when the backing `memory` pointer already meets every requested alignment.
   The current rpmalloc backing allocation guarantees natural 16-byte
   alignment, not every larger type alignment. Either align the absolute
   address, over-allocate and retain the original pointer for destruction, or
   explicitly limit the allocator's supported alignment.

5. **Creation lacks failure cleanup.** A null allocator-header allocation is
   dereferenced immediately. If the buffer allocation fails, the header is
   leaked and the returned object contains a null region. Zero-sized regions
   also need an explicit policy. Creation should validate both allocations and
   release the header on buffer failure.

6. **Lifecycle and chaining are incomplete.** There is no destroy/reset
   operation, `next` is never traversed or released, and the allocator is not
   connected to an `Arena_FunctionTable`. Before integration, the design must
   decide whether this type represents one fixed borrowed region or an owned
   chain of dynamically acquired chunks; those models have different ownership
   and destruction contracts.

7. **The implementation is thread-confined.** Every allocation mutates
   `offset` without synchronization. This is appropriate for a bump allocator,
   but the eventual Arena-kind documentation must state that its concurrency
   contract differs from the rpmalloc-backed arena.

### Slice-based revision follow-up

Replacing the separate `size` field with `byte[] memory` removes duplicated
region-size state, and advancing `offset` by `alloc_size` fixes the earlier
cursor bug. The revised implementation still has these issues:

1. **The slice conversion does not compile.** `cast(byte[0..size])` treats the
   range as part of a type. Store the allocated `byte*`, check it, and form the
   slice from the pointer expression with `ptr[0 .. size]`.

2. **Creation still needs failure handling.** Check the allocator-header
   allocation before dereferencing it. If the backing allocation fails, free
   the header rather than returning an invalid allocator or leaking it.

3. **The remaining-space calculation can underflow.** Alignment may produce an
   `offset` greater than `memory.length`; establish `offset <= memory.length`
   before calculating `memory.length - offset`.

4. **Alignment arithmetic is still unchecked.** Rounding can overflow and the
   mask formula requires a power-of-two alignment. Validate alignment and use
   checked bounds arithmetic.

5. **Backing-address alignment is still relevant.** Aligning only the relative
   offset cannot satisfy an alignment greater than that of `memory.ptr`. Either
   constrain supported alignment or align using the absolute address.

The focused compilation stopped at the invalid slice conversion, before tests
could run. No implementation fixes were applied.

### Arena integration follow-up (2026-08-28)

The integrated fixed-region backend was reviewed after its first focused test
run failed at the alignment assertion. The power-of-two condition was inverted:
valid power-of-two alignments make `alignment & (alignment - 1)` zero.

The follow-up also identified relative-offset alignment, unchecked array-size
multiplication, partial construction, nullable destruction, and unused chaining
state. The implementation now aligns the absolute backing address, uses
bounds-first padding arithmetic, rejects multiplication overflow, cleans up a
failed outer arena construction, accepts null destruction, and defines the
backend as one owned thread-confined region rather than an unimplemented chain.
Focused tests cover absolute over-alignment, zero-size allocation, array-size
overflow, exhaustion without cursor overrun, and null destruction.

## Native rpmalloc binding names (2026-08-28)

The D-specific function, type, and constant aliases in `laserd.rpmalloc` hid
the allocator identity at direct call sites and created a second naming surface
over the vendored C API. The aliases were removed and the original rpmalloc
symbols made public. Production consumers and integration tests now use names
such as `rpmalloc`, `rpfree`, `rpmalloc_heap_t`, and `rpmalloc_heap_alloc`.
The higher-level `laserd.memory.Arena` retains its backend-neutral operations.

## Bump arena backend (2026-08-28)

`laserd.memory` now includes a thread-confined bump backend whose context owns
an intrusive list of `FixedRegionAllocator` nodes. It acquires zero-initialized
8 KiB regions lazily and appends a new ordinary region after exhaustion. A
request larger than 8 KiB is served by a dedicated region sized for the request
plus worst-case alignment padding without displacing the current ordinary
region. Individual free operations are no-ops. Growing reallocations preserve
the old bytes, failed growth leaves the old allocation valid, and arena
destruction walks and releases the full region list.

Focused coverage exercises multiple ordinary regions, a 256-byte-aligned large
dedicated allocation, subsequent reuse of ordinary-region capacity, the no-op
free contract, alignment-size overflow rejection, generic typed allocation and
growth, and destruction through the common `Arena` interface.

## Hash Arena migration (2026-08-28)

`laserd.hash` now borrows a caller-owned `laserd.memory.Arena` instead of an
rpmalloc first-class heap. Table headers and combined entries-and-bins storage
are allocated and released through the Arena interface. Tables never destroy
their Arena, and callers must retain it through `st_free_table`. Reclamation on
table release is deliberately backend-specific; a bump Arena retains that
storage until whole-Arena destruction.

The hash integration suite runs against both `Arena_create_rpmalloc` and
`Arena_create_bump`. Immediate-free and deferred whole-Arena reclamation are
therefore both exercised along with the existing hash behavior, rebuild,
copying, and allocation-failure paths.

## Arena correctness review (2026-09-08)

A correctness review of `laserd.memory` against the Arena contract recorded in
DESIGN.md produced the following changes. No defect was reachable as memory
corruption through the current in-tree callers, but two were latent contract
violations and one was undefined behavior on a live path.

`fixed_region_aligned_realloc` copied with `memcpy` from a null source whenever
it grew an allocation whose old size was zero. `memcpy` requires non-null
arguments even for a zero length, and the path was live: a freshly constructed
`Array` reaching `reserve` for the first time passes a null pointer and a zero
old size. The bump backend already guarded this; the region backend now does
too.

Reallocation to a size the existing allocation already satisfies now follows
rpmalloc uniformly. Previously the region and bump backends rejected a zero
size with null while the rpmalloc backend returned the existing block, so the
same call meant "failure" on two backends and "success" on the third. All three
now retain the allocation and its bytes, and null is returned only on genuine
failure. The unused `allocator` local in the region path was removed.

The alignment contract is now validated in the `Arena` facade instead of in
individual backends. The power-of-two requirement and the rule that aligned
array allocation needs the element size to be a multiple of the alignment were
asserted only in the region and bump backends; the rpmalloc bridge checked
neither, and rpmalloc's own argument validation is compiled out
(`ENABLE_VALIDATE_ARGS` defaults to 0). Both checks now apply to every backend
from one place, through the shared `valid_alignment` helper.

`DEFAULT_ALIGNMENT` had two independent definitions: `Value.alignof` for the
region and bump backends and an inline `(void*).sizeof` repeated in each of the
three rpmalloc bridges. These agree on the supported 64-bit targets, so the
collapse to a single `DEFAULT_ALIGNMENT = (void*).sizeof` adopting the rpmalloc
convention is behavior-preserving; the private `Value` union that existed only
to spell the old value was removed.

`Arena_destroy` now clears `vtable` and `ctx` before releasing the facade, so a
stale `Arena*` that has not yet been recycled fails closed through the existing
null-vtable checks rather than dispatching into a released backend. `Arena`
documentation now states that `expandArray` only grows and returns the original
slice unshortened for a smaller count.

`library/test/memory.d` gained coverage, run against all three backends, for
growing a null zero-length slice and for reallocation requests the existing
allocation already satisfies, including a zero size. The full library suite
passes.

## Named arguments commit review (2026-12-12)

Reviewed `b044571a43` against its immediate parent `590c3c4b09`, the rebased
Laser-D base on DMD 2.114. This commit changes documentation and tests only.

1. **[P2] Parameter names alone cannot distinguish overload definitions.**
   `spec-markdown/function.md:361` says "Overloads may differ only in parameter
   names", but `int area(int width) { return 1; }` together with
   `int area(int radius) { return 2; }` is rejected as conflicting declarations,
   even when the call supplies `radius: 3`. Parameter names can filter otherwise
   valid overload candidates; they do not create distinct overload signatures.
   The example and `named_arguments_accepted.d` test use different parameter
   counts, so they do not establish the claimed rule. Correct that sentence and
   the matching comment in the acceptance test. Separate prototype/definition
   declarations offering different names are a distinct, already tested case.

Validation: all ten new `.d` test files pass using `rdmd run.d -f` with the
repository's `laserd.exe` on Windows x64, including the runner's runnable
argument permutations and exact negative diagnostic comparisons. A focused
compilation with the minimal test imports confirms the conflicting-definition
diagnostic above. Linux and macOS were not tested. No compiler or specification
fixes were applied during this review.

**Response (2026-12-12): resolved.** The function specification and matching
acceptance-test comment now describe name-based selection among otherwise valid
overloads. DESIGN.md also makes explicit that parameter names alone cannot
distinguish overload signatures. This corrects the documentation without
changing compiler behavior or test expectations.
