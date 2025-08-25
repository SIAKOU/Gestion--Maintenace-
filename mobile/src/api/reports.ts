import { ReportSchema, PaginationSchema } from "@/entities/schemas";
import { z } from "zod";
import { requestWithToken } from "@/api/request";

export const listReports = async (token: string, params: Record<string, string | number | undefined> = {}) => {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) {
    if (v !== undefined && v !== null) q.set(k, String(v));
  }
  const json = await requestWithToken(`/api/reports?${q.toString()}`, { method: "GET" }, token);
  const schema = z.object({ reports: z.array(ReportSchema), pagination: PaginationSchema.optional() });
  return schema.parse(json);
};

export const submitReport = async (token: string, id: number) => {
  const json = await requestWithToken(`/api/reports/${id}/submit`, { method: "PATCH" }, token);
  return ReportSchema.parse(json);
};


