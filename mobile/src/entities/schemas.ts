import { z } from "zod";

export const RoleSchema = z.enum(["admin", "technician", "administration"]);

export const PaginationSchema = z.object({
  total: z.number(),
  page: z.number(),
  pages: z.number(),
  limit: z.number(),
});

export const UserSchema = z.object({
  id: z.number(),
  firstName: z.string(),
  lastName: z.string(),
  email: z.string().email(),
  role: RoleSchema,
  phone: z.string().optional().nullable(),
  isActive: z.boolean().optional(),
  avatar: z.string().optional().nullable(),
  lastLogin: z.string().optional().nullable(),
  updatedAt: z.string(),
});

export const MachineSchema = z.object({
  id: z.number(),
  name: z.string(),
  reference: z.string(),
  brand: z.string().optional().nullable(),
  model: z.string().optional().nullable(),
  serialNumber: z.string().optional().nullable(),
  location: z.string().optional().nullable(),
  department: z.string().optional().nullable(),
  status: z.enum(["operational", "maintenance", "breakdown", "retired"]),
  priority: z.enum(["low", "medium", "high", "critical"]),
  image: z.string().optional().nullable(),
  updatedAt: z.string(),
});

export const MaintenanceSchema = z.object({
  id: z.number(),
  title: z.string(),
  machineId: z.number(),
  technicianId: z.number().optional().nullable(),
  scheduledDate: z.string(),
  status: z.enum(["scheduled", "in_progress", "completed", "cancelled", "overdue"]),
  frequency: z.enum(["once", "daily", "weekly", "monthly", "quarterly", "yearly"]),
  updatedAt: z.string(),
});

export const ReportSchema = z.object({
  id: z.number(),
  title: z.string(),
  workDate: z.string(),
  startTime: z.string(),
  endTime: z.string(),
  duration: z.number(),
  machineId: z.number(),
  technicianId: z.number(),
  status: z.enum(["draft", "submitted", "reviewed", "approved"]),
  updatedAt: z.string(),
});


