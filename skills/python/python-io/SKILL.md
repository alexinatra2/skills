---
name: python-io
description: Use when Python code reads files, handles encodings, runs subprocesses, or performs network I/O.
---

# Python I/O

## Text and bytes

- Be explicit about encoding at every text/bytes boundary.
- Use UTF-8 unless the format or project specifies otherwise.
- Choose an `errors=` policy deliberately; do not rely on the locale or
  platform default.
- Know whether a stream is text or binary; do not compare bytes and text
  without an explicit decode/encode.

## Paths

- Use `pathlib.Path` and `Path.open`; do not concatenate path strings.
- Use `os.PathLike` in APIs.
- Resolve and confine user-supplied paths; see `python-security`.

## Files

- Use `with` for files and connections.
- For small files, `read_text`/`write_text` is fine; stream large files in
  chunks or by line.
- Write atomically when a partial file would be harmful: write a temporary
  file on the same filesystem, flush/fsync when durability matters, then
  `os.replace`.
- Use `tempfile` for temporary paths, not hand-built names.
- Set restrictive permissions for secrets.
- Handle `FileNotFoundError`, `PermissionError`, and `IsADirectoryError`
  specifically.

## Subprocesses

- `subprocess.run([...], check=True, capture_output=True, text=True,
  timeout=...)`.
- Avoid `shell=True`; use `shlex.quote` only when a shell is required.
- Set `cwd` and `env` deliberately.
- Avoid deadlocks with large output; use `communicate`.
- Propagate exit codes and stderr; do not silently ignore a failed command.

## Network

- Set connect and read timeouts on every call.
- Verify TLS.
- Bound response sizes.
- Use connection pooling.
- Retry only transient failures, with backoff.
- Close clients and sessions in `finally`/`with`.
- Validate redirects and allowlists; see `python-security`.

## Serialization

- Use JSON, TOML, CSV, or a safe YAML loader as appropriate.
- Validate the schema at the boundary.
- Stream large payloads.
- Compression is not encryption.

## Stdio

- Use the `logging` module rather than `print` for diagnostics.
- Handle `BrokenPipeError`.
- Return meaningful exit codes.
- Keep machine-readable output on stdout and diagnostics on stderr.

## Concurrency

- Do not share file handles or sockets across threads/processes without a
  clear contract.
- Async file I/O runs in threads; use an async client for network I/O.
- Do not hold a lock across a blocking I/O call unless that is the intended
  contract.

## Testing

- Use `tmp_path` and fake transports.
- Never hit real network in unit tests.
- Do not sleep for I/O.
