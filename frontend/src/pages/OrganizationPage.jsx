import { useEffect, useState } from "react";
import { fetchOrganization, updateOrganization, fetchMembers } from "../lib/organization";

export default function OrganizationPage() {
  const [org, setOrg] = useState(null);
  const [members, setMembers] = useState([]);
  const [name, setName] = useState("");
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  useEffect(() => {
    fetchOrganization().then((d) => {
      const a = d.data.attributes;
      setOrg(d.data);
      setName(a.name);
    }).catch(() => {});
    fetchMembers().then((d) => setMembers(d.data || [])).catch(() => {});
  }, []);

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    setSuccess("");
    try {
      const d = await updateOrganization({ name });
      setOrg(d.data);
      setSuccess("Organization updated");
    } catch (err) {
      setError(err.message);
    }
  }

  return (
    <div>
      <h1>Organization</h1>

      <div className="card">
        <form onSubmit={handleSubmit}>
          {error && <p className="error-msg">{error}</p>}
          {success && <p className="success-msg">{success}</p>}
          <div className="form-group">
            <label>Name</label>
            <input value={name} onChange={(e) => setName(e.target.value)} required />
          </div>
          {org?.attributes?.slug && (
            <div className="form-group">
              <label>Slug</label>
              <input value={org.attributes.slug} disabled />
            </div>
          )}
          <div className="form-actions">
            <button className="btn-primary" type="submit">Save</button>
          </div>
        </form>
      </div>

      <h2>Members ({members.length})</h2>
      <div className="card">
        {members.map((m) => (
          <div key={m.id} className="member-row">
            <div>
              <div className="member-name">{m.attributes?.name}</div>
              <div className="member-email">{m.attributes?.email}</div>
            </div>
          </div>
        ))}
        {members.length === 0 && <p style={{ color: "var(--text)" }}>No members found.</p>}
      </div>
    </div>
  );
}
