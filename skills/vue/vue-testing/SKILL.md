---
name: vue-testing
description: Use when writing or reviewing Vue tests with Vitest, Vue Test Utils, and Playwright.
---

# Vue Testing

## Choose the layer

- Unit: pure functions, formatters, reducers, store actions.
- Component: mount with Vue Test Utils and assert rendered output and emitted events.
- End-to-end: Playwright against the built app for multi-page flows, real navigation, and network.
- Browser mode (Vitest with Playwright) when the test needs real layout, computed styles, or native events.

Do not use a component test for what a unit test can cover, and do not use E2E for a single function.

## Component tests

- Mount the component with only the dependencies it needs.
- Provide Pinia, Router, and i18n through `global.plugins`, not by mocking their internals.
- Stub `Teleport`, `Transition`, and heavy children when their behavior is irrelevant. Query teleported content on `document.body` when it is relevant.
- Assert what the user sees and does: roles, labels, text, emitted events, and props. Avoid asserting private refs or internal method calls.
- Prefer behavior over snapshots. A snapshot-only test passes while the feature is broken.
- Use `attachTo: document.body` when testing focus, selection, or measurements, and clean up afterwards.

```ts
import { flushPromises, mount } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

beforeEach(() => setActivePinia(createPinia()))

it('emits the selected id', async () => {
  const wrapper = mount(UserList, { props: { users } })
  await wrapper.get('[data-test="user-1"]').trigger('click')
  expect(wrapper.emitted('select')?.[0]).toEqual(['1'])
})
```

## Async behavior

- Await `flushPromises()` after resolving promises and `nextTick()` after state changes that affect the DOM.
- Use fake timers for debounce, polling, and animation logic; restore them after each test.
- If a component uses async `setup` or `Suspense`, await the wrapper's readiness and flush promises.
- For Router tests, `await router.isReady()` before asserting the rendered route.
- Avoid arbitrary sleeps. If a test needs one, it is hiding an unawaited update.

## Composables

- Pure composables: call them inside an `effectScope()` with plain refs.
- Composables that use lifecycle hooks, `inject`, or template refs: mount a small host component and test through it.
- Stop the scope or unmount the host so watchers do not leak into the next test.

## Pinia and Router

- Create a fresh Pinia per test. `setActivePinia(createPinia())` is enough; `createTestingPinia()` adds stubs and action spies.
- Do not reuse a store instance across tests; state leaks.
- For Router, use `createMemoryHistory()` and a real router instance with the routes under test.
- Mock HTTP at the boundary with MSW or a typed client stub, not by replacing store actions unless the store is the unit under test.

## End-to-end

- Use Playwright. Start from a seeded database or API fixture, not from UI setup in every test.
- Select by role, label, or `data-testid`. Do not bind tests to CSS classes or DOM structure.
- Test the critical flows: sign-in, checkout, create/edit/delete, permission boundaries.
- Keep authentication state in a storage-state fixture to avoid logging in for every test.

## What not to test

- Vue's own reactivity, rendering, or prop validation.
- Trivial getters with no logic.
- Exact CSS values unless the requirement is visual.
- Implementation details that a refactor should be free to change.

## Review checklist

- Each test asserts observable behavior.
- Async updates are awaited, not slept on.
- Pinia and Router instances are fresh per test.
- No snapshot-only coverage for functional behavior.
- E2E covers only critical cross-page flows.
- Tests fail for the right reason when the feature is removed.
