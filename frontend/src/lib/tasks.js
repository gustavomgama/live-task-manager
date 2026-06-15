import { api } from "./api";

export function fetchTasks(params = {}) {
  const query = new URLSearchParams(
    Object.fromEntries(Object.entries(params).filter(([, v]) => v != null && v !== ""))
  ).toString();
  return api.get(`/tasks${query ? `?${query}` : ""}`);
}

export function fetchTask(id) {
  return api.get(`/tasks/${id}`);
}

export function createTask(task) {
  return api.post("/tasks", { task });
}

export function updateTask(id, task) {
  return api.patch(`/tasks/${id}`, { task });
}

export function destroyTask(id) {
  return api.delete(`/tasks/${id}`);
}
