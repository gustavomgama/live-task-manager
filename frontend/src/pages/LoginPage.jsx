import { useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import { api, setTokens } from "../lib/api";
import { useAuth } from "../context/AuthProvider";

export default function LoginPage() {
  const [email, setEmail] = useState(() => localStorage.getItem("remembered_email") || "");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [rememberMe, setRememberMe] = useState(() => !!localStorage.getItem("remembered_email"));
  const [error, setError] = useState("");
  const { setUser } = useAuth();
  const navigate = useNavigate();

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    try {
      const data = await api.post("/auth/login", { email, password });
      setTokens(data.access_token, data.refresh_token);
      if (rememberMe) {
        localStorage.setItem("remembered_email", email);
        localStorage.setItem("remember_expires_at", Date.now() + 7 * 24 * 60 * 60 * 1000);
      } else {
        localStorage.removeItem("remembered_email");
        localStorage.removeItem("remember_expires_at");
      }
      setUser({ id: data.user.id, email: data.user.email, name: data.user.name });
      navigate("/tasks");
    } catch (err) {
      setError(err.message);
    }
  }

  return (
    <div style={{ maxWidth: 400, margin: "80px auto" }}>
      <h1 style={{ textAlign: "center", marginBottom: 32 }}>Login</h1>
      <div className="card">
        <form onSubmit={handleSubmit}>
          {error && <p className="error-msg">{error}</p>}
          <div className="form-group">
            <label>Email</label>
            <input placeholder="Email" value={email} onChange={(e) => setEmail(e.target.value)} required />
          </div>
          <div className="form-group">
            <label>Password</label>
            <div className="password-wrapper">
              <input type={showPassword ? "text" : "password"} placeholder="Password" value={password} onChange={(e) => setPassword(e.target.value)} required />
              <button type="button" className="password-toggle" onClick={() => setShowPassword(!showPassword)}>{showPassword ? "Hide" : "Show"}</button>
            </div>
          </div>
          <label style={{ display: "flex", alignItems: "center", gap: 6, fontSize: 14, marginBottom: 12, cursor: "pointer" }}>
            <input type="checkbox" style={{ width: 10 }} checked={rememberMe} onChange={(e) => setRememberMe(e.target.checked)} />
            Remember me (1 week)
          </label>
          <div className="form-actions">
            <button className="btn-primary" type="submit" style={{ width: "100%" }}>Login</button>
          </div>
          <p style={{ textAlign: "center", marginTop: 16, fontSize: 14 }}>
            <Link to="/register">Create account</Link>
          </p>
        </form>
      </div>
    </div>
  );
}
