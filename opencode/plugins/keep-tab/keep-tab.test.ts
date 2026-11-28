import { test, expect } from "bun:test"
import { initialSnapshot, observe, type Tab } from "./keep-tab"

const tabs = (...ids: string[]): Tab[] => ids.map((sessionID) => ({ sessionID }))
const active = (list: Tab[], sessionID: string): Tab[] =>
  list.map((tab) => ({ ...tab, active: tab.sessionID === sessionID }))

test("clear then new session keeps the cleared tab index", () => {
  const before = active(tabs("a", "b", "c"), "b")
  const cleared = observe(initialSnapshot, before)
  expect(cleared.move).toBeUndefined()

  const gone = observe(cleared.snapshot, active(tabs("a", "c"), "a"))
  expect(gone.move).toBeUndefined()
  expect(gone.snapshot.slot).toBe(1)

  const created = observe(gone.snapshot, active(tabs("a", "c", "d"), "d"))
  expect(created.move).toEqual({ sessionID: "d", index: 1 })
  expect(created.snapshot.slot).toBeUndefined()
})

test("new session without clear stays appended", () => {
  const before = active(tabs("a", "b"), "b")
  const seeded = observe(initialSnapshot, before)
  const created = observe(seeded.snapshot, active(tabs("a", "b", "c"), "c"))
  expect(created.move).toBeUndefined()
})

test("clear and new session in the same observation move the new tab", () => {
  const before = active(tabs("a", "b", "c"), "b")
  const seeded = observe(initialSnapshot, before)
  const created = observe(seeded.snapshot, active(tabs("a", "c", "d"), "d"))
  expect(created.move).toEqual({ sessionID: "d", index: 1 })
})

test("clearing the last tab places the new session first", () => {
  const before = active(tabs("a", "b"), "b")
  const seeded = observe(initialSnapshot, before)
  const gone = observe(seeded.snapshot, active(tabs("a"), "a"))
  expect(gone.snapshot.slot).toBe(1)

  const created = observe(gone.snapshot, active(tabs("a", "c"), "c"))
  expect(created.move).toEqual({ sessionID: "c", index: 1 })
})
