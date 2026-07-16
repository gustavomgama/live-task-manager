import { useEffect, useState } from "react";
import { useParams, useNavigate, Link } from "react-router-dom";
import { fetchTask, destroyTask } from "../lib/tasks";
import { fetchComments, createComment } from "../lib/comments";
import { getTokens } from "../lib/api";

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
  const [comments, setComments] = useState([]);
  const [newComment, setNewComment] = useState("");
  const [error, setError] = useState("");

  useEffect(() => {
    fetchTask(id)
      .then((data) => setTask(data.data))
      .catch(() => navigate("/tasks"));
  }, [id, navigate]);

  useEffect(() => {
    fetchComments(id).then((data) => setComments(data.data || []));
  }, [id]);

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
        if (msg.message && msg.message.type === "comment_created") {
          setComments((prev) => [msg.message.data, ...prev]);
        }
      } catch { /* ignore */ }
    };
    const ping = setInterval(() => {
      if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify({ command: "ping" }));
    }, 30000);
    return () => { clearInterval(ping); ws.close(); };
  }, [id]);

  async function handleDelete() {
    if (!confirm("Delete this task?")) return;
    try {
      await destroyTask(id);
      navigate("/tasks");
    } catch (err) {
      setError(err.message);
    }
  }

  async function handleSubmit(e) {
    e.preventDefault();
    if (!newComment.trim()) return;
    try {
      await createComment(id, newComment);
      setNewComment("");
      const data = await fetchComments(id);
      setComments(data.data || []);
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

      <div className="card">
        <h3 style={{ margin: "0 0 12px", fontSize: 16 }}>Comments</h3>
        <form onSubmit={handleSubmit} style={{ display: "flex", gap: 8, marginBottom: 12 }}>
          <input
            value={newComment}
            onChange={(e) => setNewComment(e.target.value)}
            placeholder="Add a comment..."
            style={{ flex: 1 }}
          />
          <button className="btn-primary" type="submit" disabled={!newComment.trim()}>Send</button>
        </form>
        {comments.length === 0 && <p style={{ color: "var(--text)", fontSize: 14 }}>No comments yet.</p>}
        {comments.map((c) => (
          <div key={c.id} style={{ padding: "8px 0", borderTop: "1px solid var(--border)" }}>
            <p style={{ margin: 0 }}>{c.attributes.content}</p>
            <small style={{ color: "var(--text)", opacity: 0.7 }}>
              {c.relationships?.author?.data?.id
                ? `User #${c.relationships.author.data.id}`
                : "Unknown"}{" "}
              &middot; {new Date(c.attributes.created_at).toLocaleString()}
            </small>
          </div>
        ))}
      </div>
    </div>
  );
}
