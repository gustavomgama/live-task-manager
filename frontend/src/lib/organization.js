import { api } from "./api";

export function fetchOrganization() {
  return api.get("/organization");
}

export function updateOrganization(data) {
  return api.patch("/organization", data);
}

export function fetchMembers() {
  return api.get("/organization/members");
}
