import { Plugin } from "@opencode/plugin/tui"
import { For, Show, createSignal } from "solid-js"

const POLL = 500

type Row = {
  id: string
  agent: string
  title: string
  running: boolean
}

export default Plugin.define({
  id: "subagent-sidebar",
  setup(context) {
    const [tick, setTick] = createSignal(0)
    const timer = setInterval(() => setTick((n) => n + 1), POLL)

    const rows = (sessionID: string): Row[] => {
      tick()
      return context.data.session
        .family(sessionID)
        .filter((id) => id !== sessionID)
        .map((id) => context.data.session.get(id))
        .filter((s) => s !== undefined)
        .map((s) => ({
          id: s.id,
          agent: s.agent ?? "subagent",
          title: s.title ?? "",
          running: context.data.session.status(s.id) === "running",
        }))
        .filter((row) => row.running)
    }

    context.ui.slot({
      append: "sidebar.content",
      render: ({ sessionID }) => (
        <Show when={rows(sessionID).length > 0}>
          <box flexDirection="column" paddingTop={1}>
            <text fg={context.theme.text.muted}>SUBAGENTS</text>
            <For each={rows(sessionID)}>
              {(row) => (
                <box flexDirection="column" paddingLeft={1}>
                  <text fg={row.running ? context.theme.text.base : context.theme.text.muted}>
                    {`${row.running ? "●" : "○"} ${row.agent}`}
                  </text>
                  <Show when={row.title !== ""}>
                    <text wrapMode="word" fg={context.theme.text.muted}>
                      {row.title}
                    </text>
                  </Show>
                </box>
              )}
            </For>
          </box>
        </Show>
      ),
    })

    return () => clearInterval(timer)
  },
})
