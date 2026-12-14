---
name: python-security
description: Use to audit Python code for injection, deserialization, path, secret, and dependency risks.
---

# Python Security

Search every trust boundary: user input, files, network, subprocess, templates,
SQL, auth, configuration, and secrets. This is not a replacement for a dedicated
security review.

## Deserialization

- Never unpickle, `marshal.loads`, `shelve`, or `joblib.load` untrusted data.
- Use JSON or a schema-validated format.
- Use `yaml.safe_load`, never `yaml.load` without a safe loader.
- Avoid `eval`, `exec`, and `compile` on untrusted input.
- Use `ast.literal_eval` for literals and a parser for everything else.
- Use `defusedxml` for untrusted XML.

## Injection

- Parameterize SQL; never interpolate values into SQL.
- Use driver placeholders, not f-strings or `%` formatting.
- Avoid `shell=True` and `os.system`.
- Pass an argument list to `subprocess.run`; set `check=True`, `timeout`, and a
  controlled environment.
- Use `shlex.quote` only when a shell is unavoidable.
- Enable Jinja2 autoescape; audit `|safe` and template injection.
- Validate LDAP/XPath/NoSQL inputs and headers.

## Paths and files

- Resolve and confine paths: `Path.resolve()` plus `is_relative_to(base)` (or
  an equivalent check).
- Reject symlink escapes.
- Use `tempfile` for temporary files and atomic `os.replace` for writes.
- Extract archives safely: `tarfile` with `filter="data"` (3.12+) and
  `zipfile` with explicit path checks.
- Reject absolute paths, `..`, and links that escape the destination.
- Set restrictive permissions for secrets.

## Secrets and crypto

- Do not hard-code secrets or log them.
- Redact tokens in `__repr__`, error messages, and traces.
- Use environment variables or a secret manager.
- Use `secrets` for tokens and passwords, not `random`.
- Hash passwords with `hashlib.scrypt`, argon2, or bcrypt.
- Compare secrets with `hmac.compare_digest`.
- Do not roll your own crypto.

## Network

- Keep TLS verification on.
- Set connect and read timeouts on every call.
- Validate redirects and allowlists to prevent SSRF.
- Do not trust the `Host` header.
- Bound response sizes.
- Validate JWT algorithms, expiry, and audience.

## Dependencies

- Use `pip-audit` or the project's scanner.
- Use Ruff `S` rules and `bandit` where appropriate.
- Commit a lockfile and use trusted indexes/hashes where required.
- Review dependency updates.

## Asserts and errors

- `assert` is not authorization or validation; it disappears under `-O`.
- Do not leak stack traces or secrets to untrusted callers.
- Log security-relevant failures without logging credentials.

## Report

Report concrete risks, exploit conditions, safer alternatives, and minimal
changes.
