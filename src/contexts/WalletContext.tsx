import React, { createContext, useContext, useState, useEffect } from 'react';
import { Receipt, UserStats } from '../types';

interface WalletContextType {
  balance: number;
  deduct: (amount: number) => void;
  stats: UserStats;
  updateStats: (updates: Partial<UserStats>) => void;
  receipts: Receipt[];
  addReceipt: (receipt: Receipt) => void;
  removeReceipt: (id: string) => void;
}

const WalletContext = createContext<WalletContextType | undefined>(undefined);

export const WalletProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [balance, setBalance] = useState(999999.99);
  const [stats, setStats] = useState<UserStats>({
    photosTaken: 0,
    paymentsMade: 0,
    moneyLost: 0,
    galleryVisits: 0,
    cameraSwitches: 0,
  });
  const [receipts, setReceipts] = useState<Receipt[]>([]);

  const deduct = (amount: number) => {
    setBalance(prev => Math.max(0, prev - amount));
    updateStats({ moneyLost: stats.moneyLost + amount });
  };
  
  const updateStats = (updates: Partial<UserStats>) => {
    setStats(prev => ({ ...prev, ...updates }));
  };

  const addReceipt = (receipt: Receipt) => {
    setReceipts(prev => [receipt, ...prev]);
  };

  const removeReceipt = (id: string) => {
    setReceipts(prev => prev.filter(r => r.id !== id));
  };

  return (
    <WalletContext.Provider value={{ balance, deduct, stats, updateStats, receipts, addReceipt, removeReceipt }}>
      {children}
    </WalletContext.Provider>
  );
};

export const useWallet = () => {
  const context = useContext(WalletContext);
  if (!context) throw new Error("useWallet must be used within WalletProvider");
  return context;
};
