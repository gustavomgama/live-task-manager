import { useEffect, useState, useCallback } from "react";
import { api, getTokens } from "../lib/api";
import { Link } from "react-router-dom";

const STATUS_BADGE = {
  pending: "badge-pending",
  in_progress: "badge-in_progress",
  done: "badge-done",
  archived: "badge-archived",
};

const PRIORITY_BADGE = {
  low: "badge-low",
  medium: "badge-medium",
  high: "badge-high",
  urgent: "badge-urgent",
};

function queryString(params) {
  const q = Object.fromEntries(
    Object.entries(params).filter(([, v]) => v != null && v !== "")
  );
  const s = new URLSearchParams(q).toString();
  return s ? `?${s}` : "";
}

export default function TaskListPage() {
  const [tasks, setTasks] = useState([]);
  const [filter, setFilter] = useState({ status: "", priority: "", q: "" });

  const loadTasks = useCallback((f) => {
    api.get(`/tasks${queryString(f)}`).then((data) => {
      setTasks(data.data || []);
    });
  }, []);

  useEffect(() => {
    loadTasks(filter);
  }, [filter, loadTasks]);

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
        if (msg.message) loadTasks(filter);
      } catch { /* ignore */ }
    };
    const ping = setInterval(() => {
      if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify({ command: "ping" }));
    }, 30000);
    return () => { clearInterval(ping); ws.close(); };
  }, [filter, loadTasks]);

  function setFilterField(field, value) {
    setFilter((prev) => ({ ...prev, [field]: value }));
  }

  return (
    <div>
      <div className="page-header">
        <h1>Tasks</h1>
        <Link className="btn-primary" to="/tasks/new" style={{ textDecoration: "none" }}>New Task</Link>
      </div>

      <div className="card" style={{ display: "flex", gap: "8px", flexWrap: "wrap", padding: "12px 16px" }}>
        <input
          placeholder="Search title..."
          value={filter.q}
          onChange={(e) => setFilterField("q", e.target.value)}
          style={{ width: "200px" }}
        />
        <select value={filter.status} onChange={(e) => setFilterField("status", e.target.value)} style={{ width: "140px" }}>
          <option value="">All statuses</option>
          <option value="pending">Pending</option>
          <option value="in_progress">In Progress</option>
          <option value="done">Done</option>
          <option value="archived">Archived</option>
        </select>
        <select value={filter.priority} onChange={(e) => setFilterField("priority", e.target.value)} style={{ width: "140px" }}>
          <option value="">All priorities</option>
          <option value="low">Low</option>
          <option value="medium">Medium</option>
          <option value="high">High</option>
          <option value="urgent">Urgent</option>
        </select>
      </div>

      <ul className="task-list">
        {tasks.map((t) => (
          <li key={t.id} className="task-item">
            <Link to={`/tasks/${t.id}`}>{t.attributes?.title}</Link>
            <div className="task-meta">
              <span className={`badge ${STATUS_BADGE[t.attributes?.status] || ""}`}>
                {t.attributes?.status?.replace("_", " ")}
              </span>
              <span className={`badge ${PRIORITY_BADGE[t.attributes?.priority] || ""}`}>
                {t.attributes?.priority}
              </span>
            </div>
          </li>
        ))}
      </ul>
      {tasks.length === 0 && <p style={{ color: "var(--text)", textAlign: "center", padding: 32 }}>No tasks found.</p>}
    </div>
  );
}
