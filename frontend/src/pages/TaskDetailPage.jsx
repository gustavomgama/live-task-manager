import { useEffect, useState } from "react";
import { useParams, useNavigate, Link } from "react-router-dom";
import { fetchTask, destroyTask } from "../lib/tasks";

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

export default function TaskDetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [task, setTask] = useState(null);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchTask(id)
      .then((data) => setTask(data.data))
      .catch(() => navigate("/tasks"));
  }, [id, navigate]);

  async function handleDelete() {
    if (!confirm("Delete this task?")) return;
    try {
      await destroyTask(id);
      navigate("/tasks");
    } catch (err) {
      setError(err.message);
    }
  }

  if (!task) return <div>Loading...</div>;

  const a = task.attributes;

  return (
    <div>
      <Link to="/tasks" style={{ fontSize: 14 }}>&larr; Back to tasks</Link>
      <div className="page-header">
        <h1>{a.title}</h1>
        <div style={{ display: "flex", gap: 8 }}>
          <button className="btn-secondary" onClick={() => navigate(`/tasks/${id}/edit`)}>Edit</button>
          <button className="btn-danger" onClick={handleDelete}>Delete</button>
        </div>
      </div>
      {error && <p className="error-msg">{error}</p>}

      <div className="card">
        <div className="detail-grid">
          <span className="detail-label">Status</span>
          <span className="detail-value"><span className={`badge ${STATUS_BADGE[a.status] || ""}`}>{a.status?.replace("_", " ")}</span></span>

          <span className="detail-label">Priority</span>
          <span className="detail-value"><span className={`badge ${PRIORITY_BADGE[a.priority] || ""}`}>{a.priority}</span></span>

          {a.due_date && <><span className="detail-label">Due date</span><span className="detail-value">{a.due_date}</span></>}

          <span className="detail-label">Created</span>
          <span className="detail-value">{new Date(a.created_at).toLocaleDateString()}</span>

          <span className="detail-label">Updated</span>
          <span className="detail-value">{new Date(a.updated_at).toLocaleDateString()}</span>
        </div>
      </div>

      {a.description && (
        <div className="card">
          <h3 style={{ margin: "0 0 8px", fontSize: 16 }}>Description</h3>
          <p style={{ whiteSpace: "pre-wrap", margin: 0 }}>{a.description}</p>
        </div>
      )}
    </div>
  );
}
