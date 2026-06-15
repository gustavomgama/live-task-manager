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
    <form onSubmit={handleSubmit}>
      <h1>{isEdit ? "Edit Task" : "New Task"}</h1>
      {error && <p style={{ color: "red" }}>{error}</p>}

      <input name="title" placeholder="Title" value={form.title} onChange={handleChange} required />

      <textarea name="description" placeholder="Description" value={form.description} onChange={handleChange} rows={4} />

      <select name="priority" value={form.priority} onChange={handleChange}>
        {PRIORITIES.map((p) => <option key={p} value={p}>{p}</option>)}
      </select>

      <select name="status" value={form.status} onChange={handleChange}>
        {STATUSES.map((s) => <option key={s} value={s}>{s}</option>)}
      </select>

      <input type="date" name="due_date" value={form.due_date} onChange={handleChange} />

      <input name="assigned_to_id" placeholder="Assigned user ID" value={form.assigned_to_id} onChange={handleChange} />

      <button type="submit">{isEdit ? "Update" : "Create"}</button>
      <button type="button" onClick={() => navigate("/tasks")}>Cancel</button>
    </form>
  );
}
