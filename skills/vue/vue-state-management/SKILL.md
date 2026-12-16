---
name: vue-state-management
description: "Use when choosing or reviewing Vue state management: local state, shared composables, Pinia, and SSR-safe stores."
---

# Vue State Management

## Pick the lightest option

Start local. Promote state only when another component or route needs it.

1. Local `ref`/`reactive` in the component.
2. Lifted state through props and emits.
3. A feature composable, or VueUse `createGlobalState` for small non-SSR apps.
4. Pinia for SSR/Nuxt, medium-to-large apps, many consumers, DevTools, plugins, or action tracing.
5. URL search params for state that should be shareable, bookmarkable, or survive refresh, such as filters and pagination.

Do not export mutable module-level reactive state. In SSR, the module lives across requests and leaks one user's data to another.

## Shared composable stores

```ts
function createCartStore() {
  const state = reactive({ items: [] as CartItem[] })
  function addItem(item: CartItem) { state.items.push(item) }
  return { state: readonly(state), addItem }
}

let store: ReturnType<typeof createCartStore> | null = null
export function useCartStore() {
  return (store ??= createCartStore())
}
```

Use this only for non-SSR apps. Create the instance per app or per request when SSR is possible.

## Pinia

- One store per domain, not one per component. Avoid a single god store.
- Use a setup store (`defineStore('cart', () => { ... })`) for composable-style code; return every piece of state and every getter so DevTools and SSR see them.
- Use an options store (`state`, `getters`, `actions`) when the team prefers the classic shape. State must be a function.
- Getters are pure derivations. Actions own mutations and may call other stores.
- `storeToRefs(store)` for state and getters; actions can be destructured directly.
- Do not destructure the store itself for state: it loses reactivity.
- `$reset()` works for options stores. Setup stores need an explicit reset action.
- Keep network calls and persistence in actions or a plugin, not in getters or components.

```ts
export const useCartStore = defineStore('cart', () => {
  const items = ref<CartItem[]>([])
  const total = computed(() => items.value.reduce((sum, item) => sum + item.price, 0))
  function add(item: CartItem) { items.value.push(item) }
  function reset() { items.value = [] }
  return { items, total, add, reset }
})

const { items, total } = storeToRefs(useCartStore())
const { add } = useCartStore()
```

## SSR and hydration

- State must be a factory. Never share a store instance between requests.
- Create a Pinia instance per request and pass it to `app.use(pinia)`.
- Serialize only the state that the client needs. Do not put secrets, tokens, or request-only objects in the store.
- Hydrate before rendering the client app. Avoid reading `window`, `document`, or `localStorage` during store setup on the server.
- Use `skipHydrate()` only for values that are intentionally client-only.

## Review checklist

- State lives at the lowest level that needs it.
- No module-level mutable state in an SSR app.
- Stores are split by domain.
- State and getters are accessed through `storeToRefs`.
- Mutations go through actions.
- Server requests never share store instances.
- Ephemeral filters are in the URL, not in a store.
