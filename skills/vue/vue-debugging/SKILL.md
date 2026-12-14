---
name: vue-debugging
description: Use when diagnosing Vue runtime warnings, lost reactivity, watcher bugs, router bugs, render errors, or hydration mismatches.
---

# Vue Debugging

Reproduce first, then isolate the layer. Console warnings are usually correct; do not suppress them to make the symptom disappear.

## Triage

| Symptom | First check |
|---|---|
| Value changes but UI does not | `.value`, destructuring, refs in collections, stale proxy |
| UI changes but old value | watcher flush timing, `nextTick`, memoization |
| Watcher fires too often or never | source shape, `deep`, conditional dependencies, async tracking |
| Route changes but view does not | reused component, params watch, router-view key |
| Works on client, breaks on server or first paint | hydration mismatch, browser-only API in setup |
| Component not found | local registration, naming, async component |

## Reactivity

- In script, a missing `.value` reads or writes the ref object, not its contents.
- Destructuring `reactive()` loses reactivity. Use `toRefs()` or read through the object.
- Refs inside arrays, `Map`, `Set`, or nested objects do not unwrap in templates; access `.value`.
- A reactive proxy is not the raw object. Identity checks against the original fail; use `toRaw()`.
- `markRaw()` an external instance that Vue should not proxy. Proxying a class instance can break private fields or `this`.
- Same-tick updates are batched. Use `await nextTick()` before measuring or reading DOM.
- Top-level `await` in `<script setup>` makes the component async. It needs a `Suspense` boundary or router handling; otherwise it renders nothing or warns.

## Computed and watchers

- A computed with a side effect can fire at unexpected times. Move the effect to a watcher.
- Mutating a computed's returned object mutates cached state. Return a copy.
- Conditional dependencies make a computed stop updating when the branch changes. Ensure every branch reads the state it needs.
- `watch(obj, ...)` needs `deep: true` to see nested changes; `watch(() => obj.prop, ...)` is narrower.
- A watcher on `reactive` object properties must use a getter. Watching the object itself is not the same as watching a property.
- Async `watchEffect` only tracks dependencies read before the first `await`. Use `watch` with explicit sources.
- Cleanup callbacks run before the next run and on stop. Use them to abort requests so stale responses do not overwrite fresh ones.
- `flush: 'post'` when the callback reads DOM or template refs.
- Deep watchers report the same object reference for old and new values. Copy the value before mutating if you need a diff.

## Rendering and components

- `<script setup>` registers components locally. A component used in a child-only template must be imported there too.
- Child refs are null unless the child calls `defineExpose`.
- Multi-root components do not inherit attrs automatically. Use `inheritAttrs: false` plus `v-bind="$attrs"` when needed.
- `v-if` and `v-for` on the same element: `v-if` runs first and cannot see the loop variable. Filter first.
- Local components are not global. Naming collisions with reserved or global names produce wrong renders.
- An in-DOM template is parsed by the browser before Vue sees it. Use SFCs or avoid invalid nesting such as `<p><div>`.

## Router

- Same route with different params reuses the component. Watch the param or use `onBeforeRouteUpdate`.
- `beforeRouteEnter` has no `this`; use the callback form.
- A guard that always returns the current route creates an infinite redirect. Check the target before returning a location.
- Confirm `router.isReady()` in tests and initial navigation before asserting the first view.

## SSR and hydration

Hydration mismatches come from markup that differs between server and client:

- invalid HTML nesting repaired differently by the browser
- `Date.now()`, `Math.random()`, `crypto.randomUUID()`, or locale/timezone formatting during render
- reading `window`, `document`, `localStorage`, or `matchMedia` during setup
- browser extensions or scripts mutating the DOM before hydration
- `v-html` content that differs between server and client
- different data fetched on each side

Move client-only work into `onMounted`, a client-only wrapper, or an effect that runs after hydration. Do not fix a mismatch by suppressing the warning; the DOM and virtual DOM are out of sync and later updates will be wrong.

## Tooling

- Vue DevTools: component tree, props, events, Pinia state, Router history, and the performance timeline.
- `onRenderTracked` and `onRenderTriggered` (development only) show which dependency triggered a render.
- `app.config.performance = true` adds component markers to the browser performance panel.
- `app.config.warnHandler` and `errorHandler` for logging, not for hiding errors.
- Check for two Vue copies when a component or injection behaves as if it is from another app.

## Review checklist

- The failing layer is identified before editing.
- Console warnings are resolved, not filtered.
- The fix removes the cause, not the symptom.
- Async cleanup, watcher flush, and param reuse are checked.
- Hydration-sensitive code runs only on the client.
