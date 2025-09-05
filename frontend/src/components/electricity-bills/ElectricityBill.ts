export interface ElectricityBill {
  id: string;
  provider: string;
  billDate: string;
  periodStart: string;
  periodEnd: string;
  consumptionKwh: number;
  amount: number;
  isPaid: boolean;
  notes?: string;
  attachments?: any[];
  createdBy: string;
  createdAt: string;
  updatedAt: string;
  creator?: any;
}
