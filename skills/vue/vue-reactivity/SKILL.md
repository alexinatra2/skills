---
name: vue-reactivity
description: "Use to audit or fix Vue reactivity: choosing ref, reactive, or shallow state; deriving with computed; and using watchers and cleanup correctly."
---

# Vue Reactivity

## Choose the state primitive

- `ref()` for primitives and for values you replace as a whole. Templates unwrap top-level refs.
- `reactive()` for a cohesive object you mutate in place. Do not destructure it; use `toRefs()` when separate bindings are needed.
- `shallowRef()` for opaque or large values you replace, not mutate: SDK clients, class instances, editor models, big immutable arrays.
- `shallowReactive()` when only top-level keys should be tracked.
- `markRaw()` for values that must never be proxied; `toRaw()` when identity comparison needs the original object.
- Do not use `shallowRef()` for primitives as a performance rule. The gain is negligible and `ref()` states the intent better.

## Derive, do not duplicate

- Use `computed` for derived values. Never mirror state into another ref with a watcher.
- Keep computed getters pure: no requests, mutations, logging, or DOM writes.
- A computed is read-only. Copy before sorting or reversing: `computed(() => [...items.value].sort(...))`.
- Conditional dependencies are fine, but every branch must read the state it needs.
- Computed values are cached and, since 3.4, only notify when the result changes. If the getter returns a new object each run, compare with `oldValue` and return the previous object when equal.
- Computed takes no arguments. Use a function or composable for parameterized derivation.

```ts
const filtered = computed(() => items.value.filter(item => item.active))

const selected = computed({
  get: () => items.value.filter(item => item.checked),
  set: (next) => { items.value = next },
})
```

## Watch side effects only

- Watch a getter for a reactive property: `watch(() => state.count, ...)`. Watching `state` deep is broader than needed.
- `watchEffect` tracks dependencies read synchronously. Dependencies read after `await` are not tracked; use `watch` for async flows.
- Use `flush: 'post'` when the callback needs updated DOM or template refs. The default `'pre'` runs before render.
- Use `deep: true` only when nested changes matter. A deep watcher on an object reports the same reference as old and new values.
- Use `immediate: true` instead of calling the same function before creating the watcher.
- Clean up async work with `onWatcherCleanup` (3.5+) inside `watch`, or the `onCleanup` callback. Abort the request and ignore stale results.
- Do not create watchers inside async callbacks or loops without stopping them; they outlive the intended scope.

```ts
watch(query, async (value, _previous, onCleanup) => {
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  const data = await search(value, controller.signal)
  results.value = data
}, { immediate: true })
```

## Values and identity

- In script, read and write `.value`. In templates, top-level refs unwrap automatically.
- Refs inside arrays, `Map`, `Set`, or nested objects do not unwrap in templates; access `.value` explicitly.
- A reactive proxy is not identical to the raw object. Compare `toRaw()` values when identity matters.
- Updates in the same tick are batched. Use `await nextTick()` before reading rendered DOM.
- Use `useTemplateRef('name')` (3.5+) or a typed `ref` for template refs. The value is null before mount and after unmount.
- Keep external, non-reactive instances out of deep reactivity with `markRaw()`.

## Audit checklist

- No state copied from other state by a watcher.
- No side effects in computed getters.
- No destructured `reactive()` object in script.
- Watchers have a narrow source and an explicit `deep` decision.
- Async watchers abort or ignore stale results.
- Every listener, timer, and observer created in setup is removed on unmount or scope dispose.
- DOM reads happen after `nextTick()` or in a post-flush watcher.
