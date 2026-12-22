// Workaround for OpenCode Mobile 1.0.3 omitting `agent` on POST /api/session,
// which makes opencode 2.6.6 reject the first prompt with "Missing key agentID".
// Runs in front of the opencode server and fills the default agent when absent.
import http from "node:http"
import net from "node:net"

const port = Number(process.env.PROXY_PORT ?? 4097)
const target = new URL(process.env.OPENCODE_TARGET ?? "http://127.0.0.1:4096")
const defaultAgent = process.env.DEFAULT_AGENT ?? "build"

const server = http.createServer((req, res) => {
  if (req.method === "POST" && req.url?.split("?")[0] === "/api/session") {
    const chunks = []
    req.on("data", (chunk) => chunks.push(chunk))
    req.on("end", () => {
      let body = Buffer.concat(chunks)
      try {
        const json = JSON.parse(body.toString() || "{}")
        if (!json.agent) json.agent = defaultAgent
        body = Buffer.from(JSON.stringify(json))
      } catch {}
      forward(req, res, body)
    })
    return
  }
  forward(req, res, null)
})

function forward(req, res, body) {
  const headers = { ...req.headers }
  if (body !== null) {
    headers["content-length"] = Buffer.byteLength(body)
    delete headers["transfer-encoding"]
  }
  const proxy = http.request(
    {
      hostname: target.hostname,
      port: target.port || 80,
      method: req.method,
      path: req.url,
      headers,
    },
    (upstream) => {
      res.writeHead(upstream.statusCode ?? 502, upstream.headers)
      upstream.pipe(res)
    },
  )
  proxy.on("error", (error) => {
    if (!res.headersSent) res.writeHead(502, { "content-type": "text/plain" })
    res.end(`proxy error: ${error.message}`)
  })
  if (body !== null) proxy.end(body)
  else req.pipe(proxy)
}

server.on("upgrade", (req, socket, head) => {
  const upstream = net.connect(Number(target.port || 80), target.hostname, () => {
    upstream.write(
      `${req.method} ${req.url} HTTP/${req.httpVersion}\r\n` +
        Object.entries(req.headers)
          .map(([key, value]) => `${key}: ${value}`)
          .join("\r\n") +
        "\r\n\r\n",
    )
    if (head.length) upstream.write(head)
    upstream.pipe(socket)
    socket.pipe(upstream)
  })
  upstream.on("error", () => socket.destroy())
  socket.on("error", () => upstream.destroy())
})

server.listen(port, "0.0.0.0", () => {
  console.log(`mobile-agent-proxy :${port} -> ${target.origin} (default agent: ${defaultAgent})`)
})
