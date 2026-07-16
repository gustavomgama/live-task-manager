import { api } from "./api";

export function fetchComments(taskId) {
  return api.get(`/tasks/${taskId}/comments`);
}

export function createComment(taskId, content) {
  return api.post(`/tasks/${taskId}/comments`, { comment: { content } });
}
