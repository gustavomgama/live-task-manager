import { useEffect } from "react";
import { getTokens } from "../lib/api";

export function useTaskChannel(onMessage) {
  useEffect(() => {
    const { access } = getTokens();
    if (!access) return;
    const ws = new WebSocket(`ws://localhost:3000/cable?token=${access}`);
    ws.onopen = () => {
      ws.send(JSON.stringify({
        command: "subscribe",
        identifier: JSON.stringify({ channel: "TaskChannel" }),
      }));
    };
    ws.onmessage = (event) => {
      try {
        const msg = JSON.parse(event.data);
        if (msg.type === "confirm_subscription") return;
        if (msg.message) onMessage(msg.message);
      } catch { /* ignore */ }
    };
    const ping = setInterval(() => {
      if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify({ command: "ping" }));
    }, 30000);
    return () => { clearInterval(ping); ws.close(); };
  }, [onMessage]);
}
