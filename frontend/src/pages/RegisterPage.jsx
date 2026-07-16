import { useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import { api, setTokens } from "../lib/api";
import { useAuth } from "../context/AuthProvider";

export default function RegisterPage() {
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [orgName, setOrgName] = useState("");
  const [error, setError] = useState("");
  const { setUser } = useAuth();
  const navigate = useNavigate();

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    try {
      const data = await api.post("/auth/register", { name, email, password, org_name: orgName });
      setTokens(data.access_token, data.refresh_token);
      setUser({ id: data.user.id, email: data.user.email });
      navigate("/tasks");
    } catch (err) {
      setError(err.message);
    }
  }

  return (
    <div style={{ maxWidth: 400, margin: "80px auto" }}>
      <h1 style={{ textAlign: "center", marginBottom: 32 }}>Register</h1>
      <div className="card">
        <form onSubmit={handleSubmit}>
          {error && <p className="error-msg">{error}</p>}
          <div className="form-group">
            <label>Organization name</label>
            <input placeholder="Acme Corp" value={orgName} onChange={(e) => setOrgName(e.target.value)} required />
          </div>
          <div className="form-group">
            <label>Your name</label>
            <input placeholder="Alice" value={name} onChange={(e) => setName(e.target.value)} required />
          </div>
          <div className="form-group">
            <label>Email</label>
            <input type="email" placeholder="alice@acme.com" value={email} onChange={(e) => setEmail(e.target.value)} required />
          </div>
          <div className="form-group">
            <label>Password</label>
            <div className="password-wrapper">
              <input type={showPassword ? "text" : "password"} placeholder="Min 8 characters" value={password} onChange={(e) => setPassword(e.target.value)} required />
              <button type="button" className="password-toggle" onClick={() => setShowPassword(!showPassword)}>{showPassword ? "Hide" : "Show"}</button>
            </div>
          </div>
          <div className="form-actions">
            <button className="btn-primary" type="submit" style={{ width: "100%" }}>Create Account</button>
          </div>
          <p style={{ textAlign: "center", marginTop: 16, fontSize: 14 }}>
            <Link to="/login">Already have an account?</Link>
          </p>
        </form>
      </div>
    </div>
  );
}
