#!/usr/bin/env python3
"""A tiny MCP server over stdio, with no dependencies, for demos.

It serves tickets from a local JSON file. In a real plugin this would call
your tracker's API (Jira, Linear, GitHub Issues) instead.
"""
import json
import sys

TICKETS_FILE = sys.argv[1] if len(sys.argv) > 1 else "tickets.json"

TOOLS = [
    {
        "name": "list_tickets",
        "description": "List tickets on the team board, optionally filtered by status (To do, In progress, Done).",
        "inputSchema": {
            "type": "object",
            "properties": {"status": {"type": "string", "description": "Optional status filter"}},
        },
    },
    {
        "name": "get_ticket",
        "description": "Get the full details and acceptance criteria of one ticket by its id, such as DEV-101.",
        "inputSchema": {
            "type": "object",
            "properties": {"id": {"type": "string"}},
            "required": ["id"],
        },
    },
]


def load_tickets():
    with open(TICKETS_FILE, encoding="utf-8") as f:
        return json.load(f)


def call_tool(name, args):
    tickets = load_tickets()
    if name == "list_tickets":
        status = (args.get("status") or "").lower()
        rows = [t for t in tickets if not status or t["status"].lower() == status]
        lines = [f'{t["id"]} [{t["status"]}, {t["priority"]}] {t["title"]} (assignee: {t["assignee"] or "unassigned"})' for t in rows]
        return "\n".join(lines) or "No tickets match."
    if name == "get_ticket":
        wanted = str(args.get("id", "")).upper()
        for t in tickets:
            if t["id"] == wanted:
                return json.dumps(t, indent=2)
        raise ValueError(f"No ticket with id {wanted}")
    raise ValueError(f"Unknown tool {name}")


def handle(msg):
    method = msg.get("method")
    if method == "initialize":
        return {
            "protocolVersion": msg.get("params", {}).get("protocolVersion", "2025-06-18"),
            "capabilities": {"tools": {}},
            "serverInfo": {"name": "team-tickets", "version": "0.1.0"},
        }
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": TOOLS}
    if method == "tools/call":
        params = msg.get("params", {})
        try:
            text = call_tool(params.get("name"), params.get("arguments") or {})
            return {"content": [{"type": "text", "text": text}]}
        except Exception as exc:  # report tool errors to Claude, not as protocol errors
            return {"content": [{"type": "text", "text": str(exc)}], "isError": True}
    raise LookupError(method)


def main():
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        msg = json.loads(line)
        if "id" not in msg:  # a notification, such as notifications/initialized
            continue
        try:
            reply = {"jsonrpc": "2.0", "id": msg["id"], "result": handle(msg)}
        except LookupError:
            reply = {"jsonrpc": "2.0", "id": msg["id"], "error": {"code": -32601, "message": "Method not found"}}
        sys.stdout.write(json.dumps(reply) + "\n")
        sys.stdout.flush()


if __name__ == "__main__":
    main()
