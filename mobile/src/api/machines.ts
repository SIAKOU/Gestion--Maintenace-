import { MachineDTO, PaginationDTO } from "@/entities/dtos";
import { z } from "zod";
import { MachineSchema, PaginationSchema } from "@/entities/schemas";
import { requestWithToken } from "@/api/request";

export const listMachines = async (token: string, params: { page?: number; limit?: number; status?: string; search?: string } = {}) => {
  const q = new URLSearchParams();
  if (params.page) q.set("page", String(params.page));
  if (params.limit) q.set("limit", String(params.limit));
  if (params.status) q.set("status", params.status);
  if (params.search) q.set("search", params.search);
  const json = await requestWithToken(`/api/machines?${q.toString()}`, { method: "GET" }, token);
  const schema = z.object({ machines: z.array(MachineSchema), pagination: PaginationSchema.optional(), statusCounts: z.record(z.number()).optional() });
  return schema.parse(json);
};


