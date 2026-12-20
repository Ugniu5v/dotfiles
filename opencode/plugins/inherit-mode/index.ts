import { Plugin } from "@opencode/plugin"

// Copy the parent agent's effective permission rules onto the top-level session.
// Child sessions inherit session-scoped rules at creation, evaluated after their
// own agent rules, so subagents run with the parent's permission mode.
export default Plugin.define({
  id: "inherit-mode",
  async setup(ctx) {
    await ctx.session.hook("prompt", async (event) => {
      const session = await ctx.session.get({ sessionID: event.sessionID })
      if (session.parentID) return
      const agent = await ctx.agent.get({ agentID: session.agent })
      const permissions = agent.data.permissions
      if (JSON.stringify(session.permissions ?? []) === JSON.stringify(permissions)) return
      await ctx.session.update({ sessionID: session.id, permissions })
    })
  },
})
