import { NavLink, Outlet, useNavigate } from "react-router-dom";
import { useAuth } from "../context/AuthProvider";
import { api, clearTokens } from "../lib/api";

export default function Layout() {
  const { user, setUser } = useAuth();
  const navigate = useNavigate();

  function handleLogout() {
    const refresh = localStorage.getItem("refresh_token");
    api.delete("/auth/logout", { refresh_token: refresh }).catch(() => {});
    clearTokens();
    setUser(null);
    navigate("/login");
  }

  return (
    <div className="app-layout">
      <aside className="sidebar">
        <h2 className="sidebar-title">Task Manager</h2>
        <nav className="sidebar-nav">
          <NavLink to="/tasks" end>Tasks</NavLink>
          <NavLink to="/profile">Profile</NavLink>
          <NavLink to="/organization">Organization</NavLink>
        </nav>
        <div className="sidebar-footer">
          <span className="sidebar-email">{user?.email}</span>
          <button className="btn-link" onClick={handleLogout}>Logout</button>
        </div>
      </aside>
      <main className="main-content">
        <Outlet />
      </main>
    </div>
  );
}
