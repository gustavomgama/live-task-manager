import { useEffect, useState } from "react";
import { useParams, useNavigate, Link } from "react-router-dom";
import { fetchTask, destroyTask } from "../lib/tasks";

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
      <Link to="/tasks">&larr; Back</Link>
      <h1>{a.title}</h1>
      {error && <p style={{ color: "red" }}>{error}</p>}
      {a.description && <p>{a.description}</p>}
      <dl>
        <dt>Status</dt><dd>{a.status}</dd>
        <dt>Priority</dt><dd>{a.priority}</dd>
        {a.due_date && <><dt>Due</dt><dd>{a.due_date}</dd></>}
        <dt>Created</dt><dd>{new Date(a.created_at).toLocaleDateString()}</dd>
      </dl>
      <button onClick={() => navigate(`/tasks/${id}/edit`)}>Edit</button>
      <button onClick={handleDelete}>Delete</button>
    </div>
  );
}
