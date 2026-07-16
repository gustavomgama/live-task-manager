import { useState } from "react";
import { api } from "../lib/api";
import { useAuth } from "../context/AuthProvider";

export default function ProfilePage() {
  const { user, setUser } = useAuth();
  const [name, setName] = useState(user?.name || "");
  const [email, setEmail] = useState(user?.email || "");
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  const [pwCurrent, setPwCurrent] = useState("");
  const [pwNew, setPwNew] = useState("");
  const [pwConfirm, setPwConfirm] = useState("");
  const [pwError, setPwError] = useState("");
  const [pwSuccess, setPwSuccess] = useState("");

  async function handleProfileSubmit(e) {
    e.preventDefault();
    setError("");
    setSuccess("");
    try {
      const data = await api.patch("/profile", { name, email });
      setUser({ id: user.id, email: data.data.attributes.email });
      setSuccess("Profile updated");
    } catch (err) {
      setError(err.message);
    }
  }

  async function handlePasswordSubmit(e) {
    e.preventDefault();
    setPwError("");
    setPwSuccess("");
    if (pwNew !== pwConfirm) { setPwError("Passwords don't match"); return; }
    try {
      await api.put("/profile/password", { current_password: pwCurrent, password: pwNew, password_confirmation: pwConfirm });
      setPwSuccess("Password changed");
      setPwCurrent("");
      setPwNew("");
      setPwConfirm("");
    } catch (err) {
      setPwError(err.message);
    }
  }

  return (
    <div>
      <h1>Profile</h1>

      <div className="card">
        <form onSubmit={handleProfileSubmit}>
          {error && <p className="error-msg">{error}</p>}
          {success && <p className="success-msg">{success}</p>}
          <div className="form-group">
            <label>Name</label>
            <input value={name} onChange={(e) => setName(e.target.value)} required />
          </div>
          <div className="form-group">
            <label>Email</label>
            <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} required />
          </div>
          <div className="form-actions">
            <button className="btn-primary" type="submit">Save</button>
          </div>
        </form>
      </div>

      <h2>Change Password</h2>
      <div className="card">
        <form onSubmit={handlePasswordSubmit}>
          {pwError && <p className="error-msg">{pwError}</p>}
          {pwSuccess && <p className="success-msg">{pwSuccess}</p>}
          <div className="form-group">
            <label>Current password</label>
            <input type="password" value={pwCurrent} onChange={(e) => setPwCurrent(e.target.value)} required />
          </div>
          <div className="form-group">
            <label>New password</label>
            <input type="password" value={pwNew} onChange={(e) => setPwNew(e.target.value)} required />
          </div>
          <div className="form-group">
            <label>Confirm new password</label>
            <input type="password" value={pwConfirm} onChange={(e) => setPwConfirm(e.target.value)} required />
          </div>
          <div className="form-actions">
            <button className="btn-primary" type="submit">Change Password</button>
          </div>
        </form>
      </div>
    </div>
  );
}
