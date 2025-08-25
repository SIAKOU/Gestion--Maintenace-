import { MaintenanceSchema, PaginationSchema } from "@/entities/schemas";
import { z } from "zod";
import { requestWithToken } from "@/api/request";

export const listMaintenance = async (token: string, params: Record<string, string | number | undefined> = {}) => {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) {
    if (v !== undefined && v !== null) q.set(k, String(v));
  }
  const json = await requestWithToken(`/api/maintenance-schedules?${q.toString()}`, { method: "GET" }, token);
  const schema = z.object({ schedules: z.array(MaintenanceSchema), pagination: PaginationSchema.optional(), stats: z.any().optional() });
  return schema.parse(json);
};


