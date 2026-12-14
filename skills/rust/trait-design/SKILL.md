---
name: trait-design
description: Use when designing or reviewing Rust traits, generics, and dyn dispatch.
---

# Trait Design

`api-design` covers the shape of individual types; this covers the trait and generic boundary.

## Generics or dyn

- Generic (static dispatch) for hot paths, zero allocation, and open extension.
- `dyn` for heterogeneous collections, plugin seams, smaller binaries, and faster compiles.
- Measure before optimizing dispatch; usually the version that reads better is right.

## Parameters

- Associated type when a type implements the trait once per target.
- Generic parameter when one type implements it for several targets (`From<T>`).
- Bounds on the `impl` or `fn`, not the struct, unless a field actually uses them.
- Accept `&str`, `&[T]`, or `impl AsRef<T>` rather than `&String` or `&Vec<T>`.

## Size and surface

- Do not add a trait with one impl unless a second impl or a test double is planned; a function is enough.
- Keep traits small. Every method is carried by every implementor.
- Prefer several small traits and a blanket impl over one wide trait.
- Every public trait is a semver commitment; adding a required method is a breaking change.

## Object safety

A trait is dyn-compatible only if it has no generic methods, no associated consts, and no method returning `Self`. Mark methods `where Self: Sized` to keep them off the `dyn` surface.

## Sealing and coherence

- Seal a public trait that downstream crates must not implement: give it a private supertrait (`mod private { pub trait Sealed {} }`).
- Blanket impls are powerful but block downstream impls and worsen error messages; reserve them for auto-trait-like behavior.
- Put `#[non_exhaustive]` on public enums and config structs, and handle it in `match`.

## `impl Trait`

- Argument position is sugar for a generic parameter.
- Return position is an opaque concrete type: good for iterators and closures, leaking less than the caller needs, and cannot be named.
- Name the type when callers must store it.
