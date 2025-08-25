export type Role = "admin" | "technician" | "administration";

export interface PaginationDTO { total: number; page: number; pages: number; limit: number }

export interface UserDTO {
  id: number;
  firstName: string;
  lastName: string;
  email: string;
  role: Role;
  phone?: string;
  isActive?: boolean;
  avatar?: string | null;
  lastLogin?: string | null;
  updatedAt: string;
}

export interface MachineDTO {
  id: number;
  name: string;
  reference: string;
  brand?: string | null;
  model?: string | null;
  serialNumber?: string | null;
  location?: string | null;
  department?: string | null;
  status: "operational" | "maintenance" | "breakdown" | "retired";
  priority: "low" | "medium" | "high" | "critical";
  image?: string | null;
  updatedAt: string;
}

export interface MaintenanceDTO {
  id: number;
  title: string;
  machineId: number;
  technicianId?: number | null;
  scheduledDate: string;
  status: "scheduled" | "in_progress" | "completed" | "cancelled" | "overdue";
  frequency: "once" | "daily" | "weekly" | "monthly" | "quarterly" | "yearly";
  updatedAt: string;
}

export interface ReportDTO {
  id: number;
  title: string;
  workDate: string;
  startTime: string;
  endTime: string;
  duration: number;
  machineId: number;
  technicianId: number;
  status: "draft" | "submitted" | "reviewed" | "approved";
  updatedAt: string;
}


