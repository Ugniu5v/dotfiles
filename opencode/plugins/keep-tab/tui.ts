import { Plugin } from "@opencode/plugin/tui"
import { initialSnapshot, observe, type Snapshot } from "./keep-tab"

const POLL_INTERVAL = 200

export default Plugin.define({
  id: "keep-tab",
  setup(context) {
    if (!context.ui.tabs.enabled()) return

    let snapshot: Snapshot = initialSnapshot

    const timer = setInterval(() => {
      const result = observe(snapshot, context.ui.tabs.list())
      snapshot = result.snapshot
      if (result.move) context.ui.tabs.move(result.move.sessionID, result.move.index)
    }, POLL_INTERVAL)

    return () => clearInterval(timer)
  },
})
