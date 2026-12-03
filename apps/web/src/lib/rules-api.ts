"use client";

import { apiFetch } from "./api";
import { useAuthStore } from "./auth-store";
import type { RuleActivityDto, RuleDto } from "@kanban/shared";

export interface ListRulesOptions {
  page?: number;
  limit?: number;
  search?: string;
  category?: string;
  actionKey?: string;
  isActive?: boolean;
}

export interface PaginatedRules {
  data: RuleDto[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
  counts: { all: number; active: number; inactive: number };
}

/**
 * React StrictMode can start the same list effect twice during development.
 * Share only requests that are currently in flight; once a request settles,
 * the key is removed so revisiting a page still fetches fresh data.
 */
const inFlightRulePages = new Map<string, Promise<PaginatedRules>>();

/** Everything the wizard sends when creating or updating a rule. */
export interface RulePayload {
  name: string;
  triggerKey: string;
  templateKey: string | null;
  category: string;
  actionKey: string;
  actionConfig: Record<string, string>;
  conditions: Array<{ field: string; operator: string; value: string; position?: number }>;
  isActive: boolean;
  stopOnError: boolean;
}

export function getToken(): string | null {
  return useAuthStore.getState().token;
}

export async function fetchRules(): Promise<RuleDto[]> {
  return apiFetch<RuleDto[]>("/rules", {}, getToken());
}

export async function fetchRulePage(options: ListRulesOptions = {}): Promise<PaginatedRules> {
  const params = new URLSearchParams();
  params.set("page", String(options.page ?? 1));
  params.set("limit", String(options.limit ?? 10));
  if (options.search?.trim()) params.set("search", options.search.trim());
  if (options.category && options.category !== "all") params.set("category", options.category);
  if (options.actionKey && options.actionKey !== "all") params.set("actionKey", options.actionKey);
  if (options.isActive !== undefined) params.set("isActive", String(options.isActive));
  const token = getToken();
  const requestKey = `${token ?? ""}|${params.toString()}`;
  const existing = inFlightRulePages.get(requestKey);
  if (existing) return existing;

  const request = apiFetch<PaginatedRules>(`/rules?${params.toString()}`, {}, token);
  inFlightRulePages.set(requestKey, request);
  const clear = () => {
    if (inFlightRulePages.get(requestKey) === request) {
      inFlightRulePages.delete(requestKey);
    }
  };
  request.then(clear, clear);
  return request;
}

export async function fetchRule(id: number | string): Promise<RuleDto> {
  return apiFetch<RuleDto>(`/rules/${id}`, {}, getToken());
}

export async function createRule(payload: RulePayload): Promise<RuleDto> {
  return apiFetch<RuleDto>("/rules", {
    method: "POST",
    body: JSON.stringify(payload),
  }, getToken());
}

export async function updateRule(id: number | string, payload: RulePayload): Promise<RuleDto> {
  return apiFetch<RuleDto>(`/rules/${id}`, {
    method: "PUT",
    body: JSON.stringify(payload),
  }, getToken());
}

export async function toggleRule(id: number, isActive: boolean): Promise<RuleDto> {
  return apiFetch<RuleDto>(`/rules/${id}/toggle`, {
    method: "PATCH",
    body: JSON.stringify({ isActive }),
  }, getToken());
}

export async function deleteRule(id: number): Promise<{ deleted: boolean }> {
  return apiFetch<{ deleted: boolean }>(`/rules/${id}`, {
    method: "DELETE",
  }, getToken());
}

export interface PaginatedActivity {
  data: RuleActivityDto[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

export interface RuleActivityActor {
  id: number;
  name: string;
  role: string | null;
}

/** Audit trail — who created/edited/deleted rules (GET /rules/activity). */
export async function fetchRuleActivity(
  options: {
    ruleId?: number;
    page?: number;
    limit?: number;
    action?: string;
    actorId?: number;
    createdFrom?: string;
    createdTo?: string;
  } = {},
): Promise<PaginatedActivity> {
  const params = new URLSearchParams();
  if (options.ruleId != null) params.set("ruleId", String(options.ruleId));
  if (options.page != null) params.set("page", String(options.page));
  if (options.limit != null) params.set("limit", String(options.limit));
  if (options.action) params.set("action", options.action);
  if (options.actorId != null) params.set("actorId", String(options.actorId));
  if (options.createdFrom) params.set("createdFrom", options.createdFrom);
  if (options.createdTo) params.set("createdTo", options.createdTo);
  const query = params.toString();
  return apiFetch<PaginatedActivity>(`/rules/activity${query ? `?${query}` : ""}`, {}, getToken());
}

/** Distinct performers in rule audit trail (for actor filter). */
export async function fetchRuleActivityActors(): Promise<RuleActivityActor[]> {
  return apiFetch<RuleActivityActor[]>("/rules/activity/actors", {}, getToken());
}
