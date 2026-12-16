---
name: vue-composables
description: "Use when writing or reviewing Vue composables: extraction boundaries, reactive inputs, return shape, and lifecycle cleanup."
---

# Vue Composables

## When to extract

Extract a composable when a substantial stateful responsibility has a focused contract: a request lifecycle, form draft state, media controls, keyboard interaction, or a reusable reactive input. One caller is enough.

Do not extract:

- a pure calculation; keep it a plain function
- a trivial local toggle; keep it in the component
- a thin `usePage()` that returns the whole page script; that moves the file, not the responsibility

If an extraction needs most of the caller's refs and callbacks, fix ownership first. Move the related state and behavior together, and pass only the capability the composable needs.

## Name and return shape

- Name composables `useX`.
- Return a plain object of named refs, computeds, and actions. A tuple is fine only for an obvious two-value API.
- Keep internal helpers private. Return the consumer-facing surface.
- Return `readonly()` state and expose actions for mutation when callers must not write directly.
- Do not return one large controller that mixes unrelated concerns. Split by responsibility.

```ts
export function useCounter(initial: MaybeRef<number> = 0) {
  const count = toRef(initial)
  const double = computed(() => count.value * 2)
  const increment = () => { count.value++ }
  return { count: readonly(count), double, increment }
}
```

## Reactive inputs

- Accept `MaybeRefOrGetter<T>` for read-only reactive inputs and `MaybeRef<T>` for writable ones.
- Resolve inputs with `toValue()` for one-off reads and `toRef()` for a watch source or writable binding.
- Do not wrap a parameter that might itself be a function (callback, predicate, comparator) in `MaybeRefOrGetter`; it may be invoked as a getter.
- Keep required dependencies as positional arguments. Use an options object for optional configuration, not to hide required inputs.
- Normalize once at the boundary, then work with refs internally.

```ts
import { computed, toValue, type MaybeRefOrGetter } from 'vue'

export function useFullName(first: MaybeRefOrGetter<string>, last: MaybeRefOrGetter<string>) {
  return computed(() => `${toValue(first)} ${toValue(last)}`)
}
```

## Lifecycle and cleanup

- A composable called from `setup()` shares the component's effect scope. Register cleanup with `onScopeDispose()` so it also works outside a component, or `onUnmounted()` when it is component-specific.
- Remove event listeners, resize and intersection observers, timers, and abort controllers on scope dispose.
- Do not create watchers or listeners inside async callbacks without tracking and stopping them.
- Module-level mutable state lives for the process lifetime. In SSR it leaks between requests. Use Pinia, or create state per call/per app.

## Testing

- Pure composables can be called in an `effectScope()` with plain refs.
- Composables that use lifecycle hooks, `inject`, or template refs need a host component. See `vue-testing`.

## Review checklist

- The composable owns one responsibility.
- Inputs are reactive only where that is useful.
- Internal state is not mutable from outside unless intended.
- Every resource created is cleaned up.
- No module-level mutable state in an SSR app.
- The return type is explicit when it is not obvious.
