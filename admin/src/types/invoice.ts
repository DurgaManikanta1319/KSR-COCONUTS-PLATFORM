export type InvoiceBillType =
  | 'TAX INVOICE'
  | 'RETAIL BILL'
  | 'WHOLESALE ESTIMATE'
  | 'DELIVERY CHALLAN';

export type InvoiceStatus = 'paid' | 'pending' | 'partial' | 'cancelled';

export interface IInvoiceItem {
  name: string;
  description?: string;
  hsnCode: string;
  unit: string;
  quantity: number;
  rate: number;
  amount: number;
}

export interface IInvoice {
  invoiceNumber: string;
  billType: InvoiceBillType;
  status: InvoiceStatus;
  issueDate: string;
  dueDate: string;
  customer: {
    name: string;
    phone: string;
    email: string;
    address: string;
    gstin: string;
  };
  dispatch: {
    deliveryZone: string;
    vehicleNumber: string;
    driverContact: string;
  };
  items: IInvoiceItem[];
  subtotal: number;
  discountPercent: number;
  discountAmount: number;
  deliveryCharge: number;
  taxPercent: number;
  taxAmount: number;
  grandTotal: number;
  amountPaid: number;
  balanceDue: number;
  paymentMethod: string;
  upiId: string;
  notes: string;
  terms: string;
}
