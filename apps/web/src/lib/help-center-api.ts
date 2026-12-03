"use client";

import { apiFetch } from "./api";
import { useAuthStore } from "./auth-store";
import type { ContractContact } from "./notifications-api";

/** รายชื่อที่ลูกค้าเห็น — มีเฉพาะโปรแกรมเมอร์ของบริษัทนั้น (ไม่มี global fallback) */
export interface HelpCenterContact {
  id: number;
  contacts: ContractContact[];
  updatedAt: string | null;
}

/** config ดิบที่แอดมินใช้แก้ใน dialog — 2 ชั้น: company → user id[] และ `appId:companyId` → user id[] */
export interface HelpCenterContactConfig {
  id: number;
  contactUsersByCompany: Record<string, number[]>;
  contactUsersByApp: Record<string, number[]>;
  updatedAt: string | null;
}

export interface ContactManagementCompany {
  id: number;
  name: string;
  apps: Array<{ id: number; name: string }>;
}

export interface ContactManagementResponse {
  data: ContactManagementCompany[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
  programmers: ContractContact[];
  config: HelpCenterContactConfig;
}

function getToken(): string | null {
  return useAuthStore.getState().token;
}

/**
 * รายชื่อที่คนล็อกอินอยู่เห็น (เซิร์ฟเวอร์อ่าน company_id จาก JWT เอง)
 * ส่ง `appId` จากสัญญาที่กด → ใช้คนของแอปนั้น (ถ้าไม่มี → ค่าบริษัท)
 */
export function fetchHelpCenterContact(appId?: number): Promise<HelpCenterContact> {
  const query = appId != null ? `?appId=${appId}` : "";
  return apiFetch<HelpCenterContact>(`/help-center/contact${query}`, {}, getToken());
}

/** config เต็มสำหรับ dialog จัดการผู้ติดต่อ (แอดมินเท่านั้น) */
export function fetchHelpCenterContactConfig(): Promise<HelpCenterContactConfig> {
  return apiFetch<HelpCenterContactConfig>("/help-center/contact/config", {}, getToken());
}

/** ตัวเลือกโปรแกรมเมอร์ใน dialog "จัดการผู้ติดต่อ" (แอดมินเท่านั้น) */
export function fetchProgrammerContacts(): Promise<ContractContact[]> {
  return apiFetch<ContractContact[]>("/help-center/programmers", {}, getToken());
}

export function fetchContactManagement(
  page = 1,
  limit = 5,
  search = "",
): Promise<ContactManagementResponse> {
  const params = new URLSearchParams({ page: String(page), limit: String(limit) });
  if (search.trim()) params.set("search", search.trim());
  return apiFetch<ContactManagementResponse>(
    `/help-center/contact-management?${params.toString()}`,
    {},
    getToken(),
  );
}

export function updateHelpCenterContact(input: {
  contactUsersByCompany?: Record<string, number[]>;
  contactUsersByApp?: Record<string, number[]>;
}): Promise<HelpCenterContactConfig> {
  return apiFetch<HelpCenterContactConfig>(
    "/help-center/contact",
    { method: "PATCH", body: JSON.stringify(input) },
    getToken(),
  );
}
