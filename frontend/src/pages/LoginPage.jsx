import { useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import { api, setTokens } from "../lib/api";
import { useAuth } from "../context/useAuth";

export default function LoginPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const { setUser } = useAuth();
  const navigate = useNavigate();

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    try {
      const data = await api.post("/auth/login", { email, password });
      setTokens(data.access_token, data.refresh_token);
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
            <input placeholder="Email" value={email} onChange={(e) => setEmail(e.target.value)} />
          </div>
          <div className="form-group">
            <label>Password</label>
            <input type="password" placeholder="Password" value={password} onChange={(e) => setPassword(e.target.value)} />
          </div>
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
