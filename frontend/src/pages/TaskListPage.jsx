import { useEffect, useState } from "react";
import { api, clearTokens } from "../lib/api";
import { useAuth } from "../context/useAuth";
import { useNavigate, Link } from "react-router-dom";

export default function TaskListPage() {
  const [tasks, setTasks] = useState([]);
  const { user, setUser } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    api
      .get("/tasks")
      .then((data) => {
        setTasks(data.data || []);
      })
      .catch(() => {});
  }, []);

  function handleLogout() {
    const refresh = localStorage.getItem("refresh_token");
    api.delete("/auth/logout", { refresh_token: refresh }).catch(() => {});
    clearTokens();
    setUser(null);
    navigate("/login");
  }

  return (
    <div>
      <header>
        <span>{user?.email}</span>
        <button onClick={handleLogout}>Logout</button>
      </header>
      <h1>Tasks</h1>
      <Link to="/tasks/new">New Task</Link>
      <ul>
        {tasks.map((t) => (
          <li key={t.id}>
            <Link to={`/tasks/${t.id}`}>{t.attributes?.title}</Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
