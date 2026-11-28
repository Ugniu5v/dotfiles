// Pure placement logic for the keep-tab TUI plugin.
// Session tabs append at the end, so /clear loses the cleared tab's position.
// Remember the index of the tab that disappeared and put the next session there.

export type Tab = { readonly sessionID: string; readonly active?: boolean }

export type Snapshot = {
  readonly ids: readonly string[]
  readonly active?: { readonly sessionID: string; readonly index: number }
  readonly slot?: number
}

export type Move = { readonly sessionID: string; readonly index: number }

export const initialSnapshot: Snapshot = { ids: [] }

export function observe(previous: Snapshot, tabs: readonly Tab[]): { snapshot: Snapshot; move?: Move } {
  const ids = tabs.map((tab) => tab.sessionID)
  const activeIndex = tabs.findIndex((tab) => tab.active)
  const added = tabs.flatMap((tab, index) =>
    previous.ids.includes(tab.sessionID) ? [] : [{ sessionID: tab.sessionID, index }],
  )
  // Keep the last active tab while it is missing: the index it left behind is the slot.
  const lost = previous.active !== undefined && !ids.includes(previous.active.sessionID)
  const active =
    activeIndex !== -1 ? { sessionID: tabs[activeIndex].sessionID, index: activeIndex } : previous.active
  const snapshot: Snapshot = { ids, active, slot: lost ? previous.active?.index : previous.slot }

  const placed = Math.min(snapshot.slot ?? 0, Math.max(0, tabs.length - 1))
  if (snapshot.slot !== undefined && added.length === 1) {
    return { snapshot: { ...snapshot, slot: undefined }, move: { sessionID: added[0].sessionID, index: placed } }
  }

  return { snapshot }
}
