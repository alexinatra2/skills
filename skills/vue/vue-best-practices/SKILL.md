---
name: vue-best-practices
description: "Use when writing or reviewing Vue components: SFC structure, component boundaries, props and events, template rules, and styling."
---

# Vue Best Practices

Confirm the project's existing style before changing anything. New code defaults to the Composition API with `<script setup lang="ts">`; existing Options API or JSX code stays as it is unless the task is to migrate it.

## Single-file components

- One component per `.vue` file. Colocate template, script, and scoped styles.
- Use PascalCase filenames and imports, or the project's consistent kebab-case. Do not mix casing.
- Component names are multi-word except the root `App`, which avoids collisions with HTML elements.
- Keep section order consistent: `<script>`, `<template>`, `<style>`.
- Prefer `<script setup>`. It removes boilerplate and gives the best type inference.
- Keep templates declarative. Move multi-branch expressions, filtering, sorting, and formatting into `computed` or script functions.

## Component boundaries

- Split by responsibility and shared invariants, not line count. A single-use component or composable is valid when it isolates a substantial responsibility.
- Keep the state, actions, and cleanup that maintain one invariant together.
- Let route and root components compose features; feature components own their UI and state.
- Do not add a wrapper component only to rename props in a hot list. Instances cost more than plain DOM nodes.

## Data flow

- Props down, events up. Never mutate a prop; emit an event, use `v-model`, or copy it locally.
- Prefer props and emits over calling child methods through template refs. Refs are for imperative actions such as focus, scroll, or media control.
- Use `defineModel` for `v-model` (Vue 3.4+) and handle modifiers in the child deliberately.
- Use `provide`/`inject` for cross-tree dependencies that intermediate components should not relay. Type the key with `InjectionKey<T>`, and keep mutations in the provider behind explicit actions.

## Props and emits

- Type-based `defineProps<Props>()`; give optional props defaults with reactive destructuring (3.5+) or `withDefaults`.
- Destructured props stay reactive in 3.5+, but pass getters to watchers and composables: `watch(() => count, ...)`.
- Validate plain-JavaScript props at trust boundaries. TypeScript types do not check runtime input.
- Declare emitted payloads, including the event name and argument order.
- Keep props stable. Passing a shared changing value (such as `activeId`) to every row forces every row to update; compute the row's boolean in the parent instead.

## Templates

- Give every `v-for` a stable `:key`, normally the item id. Do not use the array index for lists that reorder.
- Never put `v-if` and `v-for` on the same element. Filter in a `computed` first.
- Choose `v-show` for frequent toggles and `v-if` for expensive or rarely mounted content. `v-show` keeps children mounted and preserves their state.
- Never render untrusted content with `v-html`. Use text interpolation unless the HTML is trusted and sanitized.
- Keep event handlers small. Move logic into named functions when the template becomes hard to scan.
- Use semantic HTML, labels, and keyboard behavior; `<div @click>` is not a button.

## Styling

- Use `<style scoped>` for component styles. Keep resets, tokens, and typography in one global stylesheet.
- Prefer class selectors over element selectors in scoped CSS.
- Use `:deep()` sparingly, for third-party markup you cannot change.
- Use CSS variables for themeable values instead of inline styles.
- Let the project's formatter decide property order and quoting; do not reformat unrelated CSS.

## Review checklist

- Props are read-only and fully typed.
- Emitted events carry typed payloads.
- Derived values use `computed`, not duplicated state.
- Lists have stable keys and no `v-if`/`v-for` conflict.
- No untrusted `v-html`, URL, or style binding.
- State that changes together lives together.
- Scoped styles do not leak through `:deep()`.
