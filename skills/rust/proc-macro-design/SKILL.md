---
name: proc-macro-design
description: "Use when implementing Rust procedural macros: derive, attribute, or function-like."
---

# Proc Macro Design

A proc macro is `TokenStream -> TokenStream`. Split it into two steps: parse the input into a typed syntax tree, then implement `ToTokens` to emit output. Never work on raw token text.

## Crate

- `[lib] proc-macro = true`; depend on `syn` for parsing and `quote` for emitting; `proc-macro2` when those types cross into a normal crate.
- Keep the crate thin: parse, validate, emit. Integration tests go in a separate crate that depends on it.
- Any other dependency here is paid by every downstream build.

## Parse

- Declare the grammar: `#[proc_macro_derive(Foo, attributes(foo))]`, `#[proc_macro_attribute]`, or `#[proc_macro]`.
- Parse into the narrowest type: `syn::parse_macro_input!(input as DeriveInput)` or `input.parse::<T>()`.
- Write a custom `syn::parse::Parse` impl with `ParseStream` when no `syn` type matches.
- Validate here: generics, lifetimes, field shapes, unsupported combinations. Fail through `syn::Error::new_spanned(tokens, "...")` so the span points at the user's code.
- Never `panic!`; return `.to_compile_error()` as the output stream.

## Emit

- Build output with `quote!` or a `ToTokens` impl. Reuse the input's `Ident`s and `Generics` instead of rebuilding names.
- Thread generics correctly: `impl #impl_generics Trait for #name #ty_generics #where_clause`.
- Use `quote_spanned!` with parsed spans for diagnostics; emit only what is needed and keep generated identifiers collision-resistant.

## Test

- Cover valid input, each rejected shape with its error message, generics and lifetimes, and hygiene.
- Put compile-fail assertions in `trybuild`.
