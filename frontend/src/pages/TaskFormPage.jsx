import { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import { createTask, updateTask, fetchTask } from "../lib/tasks";

const PRIORITIES = ["low", "medium", "high", "urgent"];
const STATUSES = ["pending", "in_progress", "done", "archived"];

export default function TaskFormPage() {
  const { id } = useParams();
  const isEdit = Boolean(id);
  const navigate = useNavigate();

  const [form, setForm] = useState({
    title: "",
    description: "",
    status: "pending",
    priority: "low",
    due_date: "",
    assigned_to_id: "",
  });
  const [error, setError] = useState("");

  useEffect(() => {
    if (!isEdit) return;
    fetchTask(id)
      .then((data) => {
        const attrs = data.data.attributes;
        setForm({
          title: attrs.title || "",
          description: attrs.description || "",
          status: attrs.status || "pending",
          priority: attrs.priority || "low",
          due_date: attrs.due_date || "",
          assigned_to_id: data.data.relationships?.assigned_to?.data?.id || "",
        });
      })
      .catch(() => navigate("/tasks"));
  }, [id, isEdit, navigate]);

  function handleChange(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    try {
      const payload = { ...form };
      if (!payload.due_date) delete payload.due_date;
      if (!payload.assigned_to_id) delete payload.assigned_to_id;
      if (isEdit) {
        await updateTask(id, payload);
      } else {
        await createTask(payload);
      }
      navigate("/tasks");
    } catch (err) {
      setError(err.message);
    }
  }

  return (
    <div>
      <h1>{isEdit ? "Edit Task" : "New Task"}</h1>
      <div className="card">
        <form onSubmit={handleSubmit}>
          {error && <p className="error-msg">{error}</p>}
          <div className="form-group">
            <label>Title</label>
            <input name="title" value={form.title} onChange={handleChange} required />
          </div>
          <div className="form-group">
            <label>Description</label>
            <textarea name="description" value={form.description} onChange={handleChange} rows={4} />
          </div>
          <div style={{ display: "flex", gap: 16 }}>
            <div className="form-group" style={{ flex: 1 }}>
              <label>Priority</label>
              <select name="priority" value={form.priority} onChange={handleChange}>
                {PRIORITIES.map((p) => <option key={p} value={p}>{p}</option>)}
              </select>
            </div>
            <div className="form-group" style={{ flex: 1 }}>
              <label>Status</label>
              <select name="status" value={form.status} onChange={handleChange}>
                {STATUSES.map((s) => <option key={s} value={s}>{s}</option>)}
              </select>
            </div>
          </div>
          <div style={{ display: "flex", gap: 16 }}>
            <div className="form-group" style={{ flex: 1 }}>
              <label>Due date</label>
              <input type="date" name="due_date" value={form.due_date} onChange={handleChange} />
            </div>
            <div className="form-group" style={{ flex: 1 }}>
              <label>Assigned to (user ID)</label>
              <input name="assigned_to_id" value={form.assigned_to_id} onChange={handleChange} />
            </div>
          </div>
          <div className="form-actions">
            <button className="btn-primary" type="submit">{isEdit ? "Update" : "Create"}</button>
            <button className="btn-secondary" type="button" onClick={() => navigate("/tasks")}>Cancel</button>
          </div>
        </form>
      </div>
    </div>
  );
}
