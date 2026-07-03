export interface Fee {
  name: string;
  amount: number;
}

export interface Receipt {
  id: string;
  date: string;
  action: string;
  fees: Fee[];
  total: number;
}

export interface UserStats {
  photosTaken: number;
  paymentsMade: number;
  moneyLost: number;
  galleryVisits: number;
  cameraSwitches: number;
}
