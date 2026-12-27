# Binding Architecture (layered rebinding)

This document defines the target architecture for the rebinding effort and the
contract each layer must honour. The **decoder** is the implemented reference
slice; every other module group was migrated by following the same pattern, and the
rollout is complete (see `docs/binding-coverage.md`).

## Layers

```
Layer 3  Idiomatic Mojo API      src/miniaudio/decoder.mojo, result.mojo, _lib.mojo, __init__.mojo
           RAII (__del__), raises MaError, List/Span buffers, SampleFormat, no `bridge` arg
Layer 2  Binding layer           src/miniaudio/_ffi/decoder_raw.mojo
           free functions, 1:1 over the shim, return MaResult / MaCount, no policy
Layer 1  Thin native shim        src/native/ma_shim*.{h,c}  ->  build/libma_shim.so
           opaque alloc/free + field accessors + config marshalling + forward to real ma_*
Layer 0  Vendored miniaudio      vendor/miniaudio/*  (unchanged)
```

### Layer 1 — thin shim contract (`ma_shim*.c`)
- Allocation only: `malloc`/`calloc` of an miniaudio handle plus a small
  `initialized` bookkeeping flag. **No** scenario logic, synthesis, format
  matrices, or smoke flows (those belong in Mojo tests).
- Config marshalling is limited to building the standard `ma_*_config` from
  primitive args and forwarding to the real `ma_*` function.
- Field reads go through miniaudio's public query APIs (e.g.
  `ma_decoder_get_data_format`) because Mojo cannot read C struct layout.
- Every entry point returns a raw `ma_result` int (or a documented sentinel).
- Sample-format codes equal miniaudio's `ma_format` enum: unknown=0, u8=1,
  s16=2, s24=3, s32=4, f32=5.

### Layer 2 — binding layer contract (`_ffi/*_raw.mojo`)
- Per-domain **free functions** taking `lib: MaLib` + raw handle. This avoids
  the previous 439-method monolith.
- Marshals Mojo types to the C ABI and returns the raw code (or `MaCount` =
  `(result, value)` for uint64 out-params). **No** lifecycle/error policy.
- This is the layer the contract tests target directly (positive + negative).

### Layer 3 — API contract (`decoder.mojo` etc.)
- RAII types own the handle and clean up in `__deinit__`; no manual `close`.
- The loaded library is shared via `ArcPointer[MaLib]`; **no `bridge` argument**
  is threaded through methods.
- Every raising function is `raises MaError`. `MaError.result` is the `MaResult`
  (`ma_result`, all values, open to codes it does not declare, so `match e.result: case .AT_END:`);
  the message is `MaLib.error(action, result)`: `<action>: MA_X - <description> (<code>)`.
  Wrapper-side checks use the code miniaudio would have used: bad input
  `INVALID_ARGS`, wrong state `INVALID_OPERATION`, failed alloc `OUT_OF_MEMORY`.
  Keep a `try` that reads `e.result` free of plain-`raises` calls, or `e` widens to `Error`.
- Buffers are `List[Float32]` / `List[UInt8]` / `Span` — never `String`.
- For `init_memory`, the API keeps the source bytes alive for the decoder's
  lifetime (miniaudio references, does not copy, the memory).

## Conventions established this slice
- Library path resolved centrally: `MINIAUDIO_MOJO_LIB` env var, else
  `build/libma_shim.so` (`MaLib.default()`). Never hardcoded per call site.
- Tests use `std.testing` (`assert_*`, `assert_raises`,
  `TestSuite.discover_tests[__functions_in_module()]().run()`); the removed
  `mojo test` CLI is not used.
- C pointers (`_cptr.mojo`): a `T*` that may be NULL is `CPtr[T]` / `COpaquePtr`
  (`Optional[Pointer]`, same size and C ABI). As a direct `lib.call[...]` argument write `NULL`:
  a bare `None` has no bytes, and `call` rejects it at compile time.
- Shim objects have one handle type per kind: `ma_shim_x_alloc` returns
  `Optional[Handle["x"]]`, the raw functions take `HandleArg["x"]` (a handle, its
  `Optional`, or `None`, which reaches C as NULL), and the API layer unwraps once with
  `guard case .some(ptr) = raw.x_alloc(...) else:`. Passing a sound where an engine is
  expected does not compile. The generic node calls take `AnyNodeArg`: only the four
  kinds the shim keeps in `ma_shim_any_node`.
- Mode parameters of the API layer are enums and flag parameters are `Flags[kind]`
  (`SoundFlags`, `ResourceFlags`, ...), in `_modes.mojo`; the C integer appears only in
  the call into the raw layer. Job type codes stay `UInt16`: programs add their own.
  `check-compile-fail` compiles `tests/compile_fail/*.mojo` and expects an error on each
  `# expect-error` line.
- C enums are Mojo `enum`s with `code()` and `from_code()` (the layout of `enum` is
  not a stable ABI, so it never crosses to C). `check-enum-values` compares both
  with miniaudio.h.
- Borrowed pointers (`ma_engine_get_node_graph/endpoint/log/device/resource_manager`,
  `ma_sound_get_data_source`): a function that hands back a pointer into an object
  someone else owns is bound as a *view* -- another handle of the owning family's
  own Mojo type (`NodeGraph.of_engine`, `EndpointNode.of_engine`, `Log.of_engine`,
  `Device.of_engine`, `ResourceManager.of_engine`, `Sound.data_source`), so every
  existing method of that family works on it. In the shim the handle holds *what it
  borrows from* (the engine handle, or a reference on the sound's bookkeeping
  shell), not an object, and resolves the real pointer on every call: a view of a
  torn-down owner answers `MA_INVALID_ARGS` instead of dangling. A view never
  uninitialises what it points at (free/uninit just hand it back), and anything
  that would *keep* the pointer past the view's life (a chain link, a node, a
  sound) refuses it. On the Mojo side an engine view holds an `ArcPointer[Engine]`
  so the engine outlives the view and everything built against it.
- Whatever a config or a sound is built from is kept alive by the Mojo object that
  carries it (`SoundConfig` holds its data source / group / engine node until the
  sound is built, then the `Sound` holds them), because miniaudio only keeps raw
  pointers.
- Mojo destroys a value after its **last use**, not at the end of the scope. In
  tests that read from an engine or node graph, touch every sound / group / node
  *after* the read, or it is dropped (and detaches) before the read happens.

## Build & test
```bash
pixi run build-shim     # build build/libma_shim.so
pixi run test-decoder   # build shim + gen wav + run binding & API test suites
pixi run test           # alias for the full new-suite (grows per slice)
```

## Migration rollout
Complete: every function in the inventory is either bound or a documented exclusion
(996 / 996 bindable, user callbacks included since roadmap step 18; see `docs/binding-coverage.md` for the per-family matrix and the order the
families were migrated in). Each domain's shim functions live in a `src/native/ma_shim_*.c` file
(`ma_shim.c` itself holds the decoder, encoder and device slices), its raw module
under `src/miniaudio/_ffi/`, its RAII type under `src/miniaudio/`, and its test files under `tests/`
(wired into the `test` task). A new family, if the inventory grows, follows the same template.

The pre-migration layers (`src/api`, `src/ffi`, the fat `src/native/miniaudio_shim.*`, the
`main.mojo` env-var smoke dispatcher, the `tests/miniaudio_*_contract.mojo` suites and
`examples/native_smoke.c`) were removed on 2026-11-01 once every group was migrated; they remain
in git history. `examples/play_file.mojo` (`pixi run play`) replaces the playback smoke.
