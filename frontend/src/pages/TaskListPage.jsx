import { useEffect, useState, useCallback } from "react";
import { Link } from "react-router-dom";
import { fetchTasks } from "../lib/tasks";
import { STATUS_BADGE, PRIORITY_BADGE } from "../lib/badges";
import { useTaskChannel } from "../hooks/useTaskChannel";

export default function TaskListPage() {
  const [tasks, setTasks] = useState([]);
  const [filter, setFilter] = useState({ status: "", priority: "", q: "" });

  const loadTasks = useCallback((f) => {
    fetchTasks(f).then((data) => setTasks(data.data || []));
  }, []);

  useEffect(() => {
    loadTasks(filter);
  }, [filter, loadTasks]);

  useTaskChannel(useCallback(() => loadTasks(filter), [filter, loadTasks]));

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
