---
name: python-native-code
description: Use when writing or reviewing Python bindings, ctypes/cffi, C extensions, and buffer-protocol code.
---

# Python Native Code

Use native code only for a measured CPU hotspot, an existing native library, an
OS API, or hardware access. Try pure Python, NumPy, or an existing binding
first. `python-security` covers untrusted input; `python-performance` covers
whether native code is warranted.

## Options

- `ctypes`: stdlib, no build step, manual signatures.
- `cffi`: ABI or API mode, safer declarations.
- C extension with `Py_LIMITED_API`/abi3.
- `pybind11` or `nanobind`.
- Rust `pyo3`.
- Cython.

Follow the project's build and distribution constraints; do not introduce a
new toolchain for a small hotspot.

## Memory and lifetime

- Document ownership: who allocates, who frees, and for how long.
- Never let Python hold a pointer past the owner's lifetime.
- Check buffer sizes, null pointers, integer widths/overflow, alignment,
  endianness, and `struct` formats.
- Validate lengths before copying.
- Handle empty and huge inputs explicitly.

## GIL and threads

- Release the GIL only around work that touches no Python objects.
- Reacquire before calling back into Python.
- Keep callbacks alive and handle exceptions across the boundary.
- Know whether the extension supports free-threaded builds.

## ctypes

- Set `argtypes` and `restype`.
- Use `use_errno`/`use_last_error` where relevant.
- Keep `c_char_p`/`create_string_buffer` lifetimes correct.
- Use `CFUNCTYPE` callbacks with a retained reference.
- Define `Structure`/`Union` fields with correct layout and alignment.
- Use `ctypes.sizeof` and `byref` deliberately.

## Errors

- Translate native errors into specific Python exceptions.
- Preserve errno and context.
- Do not return sentinel values or leak resources.
- Do not let a Python exception unwind through C frames.

## Build and distribution

- Use the project's build backend.
- Produce abi3 wheels when possible.
- Use `cibuildwheel` and `auditwheel`/`delvewheel` for distribution.
- Ship type stubs and `py.typed`.
- Test on every supported OS/architecture.

## Testing

- Test against a pure-Python reference.
- Property/fuzz the boundary.
- Check free-threaded builds if supported.
- Run sanitizers, `valgrind`, and `faulthandler` where applicable.
- Test ABI compatibility and import on a clean environment.

## Performance

- Measure call overhead.
- Batch calls and avoid copies.
- Use the buffer protocol/NumPy rather than per-element Python callbacks.
- Release the GIL for long-running work.

## Security

- Treat untrusted input as hostile.
- Check sizes, formats, and ownership before passing pointers or lengths into
  native code.
- Do not expose arbitrary memory access.
