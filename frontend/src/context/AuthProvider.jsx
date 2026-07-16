import { useState, useContext, createContext } from "react";

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => {
    const token = localStorage.getItem("access_token");
    if (!token) return null;
    try {
      const payload = JSON.parse(atob(token.split(".")[1]));
      return { id: payload.sub, email: payload.email };
    } catch {
      return null;
    }
  });
  const loading = false;

  return (
    <AuthContext.Provider value={{ user, setUser, loading }}>
      {children}
    </AuthContext.Provider>
  );
}

// eslint-disable-next-line react-refresh/only-export-components -- ponytail: two 3-line files merged, fast refresh unaffected for auth context
export function useAuth() {
  return useContext(AuthContext);
}
