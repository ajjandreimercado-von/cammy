import React, { useState, useEffect, useRef } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { useWallet } from '../contexts/WalletContext';
import { RANDOM_FEE_NAMES, LOADING_MESSAGES, SUCCESS_MESSAGES } from '../constants';
import { Fee, Receipt } from '../types';
import { Loader2, CheckCircle2, Receipt as ReceiptIcon, X } from 'lucide-react';

interface PaymentModalProps {
  actionName: string;
  baseFee: number;
  onComplete: (success: boolean) => void;
}

export default function PaymentModal({ actionName, baseFee, onComplete }: PaymentModalProps) {
  const { deduct, addReceipt, updateStats, stats } = useWallet();
  const [stage, setStage] = useState<'details' | 'loading' | 'success' | 'receipt'>('details');
  const [fees, setFees] = useState<Fee[]>([]);
  const [total, setTotal] = useState(0);
  const [loadingMsg, setLoadingMsg] = useState('');
  const [successMsg, setSuccessMsg] = useState('');
  
  useEffect(() => {
    // Generate random fees
    const numExtraFees = Math.floor(Math.random() * 4) + 2; // 2 to 5 extra fees
    const extraFees: Fee[] = [];
    const shuffledNames = [...RANDOM_FEE_NAMES].sort(() => 0.5 - Math.random());
    
    for (let i = 0; i < numExtraFees; i++) {
      extraFees.push({
        name: shuffledNames[i],
        amount: Math.floor(Math.random() * 20) + 1,
      });
    }

    const allFees = [
      { name: actionName, amount: baseFee },
      ...extraFees,
    ];
    
    setFees(allFees);
    setTotal(allFees.reduce((sum, fee) => sum + fee.amount, 0));
  }, [actionName, baseFee]);

  const handlePay = () => {
    setStage('loading');
    
    // Cycle loading messages
    let msgIndex = 0;
    const shuffledMsgs = [...LOADING_MESSAGES].sort(() => 0.5 - Math.random());
    setLoadingMsg(shuffledMsgs[0]);
    
    const interval = setInterval(() => {
      msgIndex++;
      if (msgIndex < shuffledMsgs.length) {
        setLoadingMsg(shuffledMsgs[msgIndex]);
      }
    }, 800);

    setTimeout(() => {
      clearInterval(interval);
      deduct(total);
      
      const receipt: Receipt = {
        id: `TXN-${Math.random().toString(36).substr(2, 9).toUpperCase()}`,
        date: new Date().toLocaleString(),
        action: actionName,
        fees,
        total
      };
      addReceipt(receipt);
      updateStats({ paymentsMade: stats.paymentsMade + 1 });
      
      setSuccessMsg([...SUCCESS_MESSAGES].sort(() => 0.5 - Math.random())[0]);
      setStage('success');
      
      setTimeout(() => {
        setStage('receipt');
      }, 2000);
    }, 3000);
  };

  return (
    <div className="fixed inset-0 z-[100] flex items-center justify-center p-4 bg-black/60 backdrop-blur-sm font-sans">
      <motion.div 
        initial={{ opacity: 0, scale: 0.95, y: 20 }}
        animate={{ opacity: 1, scale: 1, y: 0 }}
        exit={{ opacity: 0, scale: 0.95, y: 20 }}
        className="w-full max-w-sm bg-zinc-900 rounded-3xl border border-zinc-800 shadow-2xl overflow-hidden text-white"
      >
        <AnimatePresence mode="wait">
          {stage === 'details' && (
            <motion.div key="details" initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} className="bg-zinc-900">
              <div className="p-5 border-b border-zinc-800 flex justify-between items-center bg-zinc-900/50">
                <div>
                  <h2 className="text-lg font-medium text-white">Payment Required</h2>
                  <p className="text-xs text-zinc-500">{actionName}</p>
                </div>
                <button onClick={() => onComplete(false)} className="p-2 -mr-2 bg-zinc-800 rounded-full hover:bg-zinc-700 transition-all text-zinc-400">
                  <X size={20} />
                </button>
              </div>
              
              <div className="p-6 bg-zinc-900 border-b border-zinc-800">
                <div className="space-y-3 font-medium text-sm text-zinc-400">
                  {fees.map((fee, idx) => (
                    <div key={idx} className="flex justify-between items-end pb-1">
                      <span>{fee.name}</span>
                      <span className="text-zinc-200">₱{fee.amount.toFixed(2)}</span>
                    </div>
                  ))}
                </div>
                
                <div className="mt-6 pt-4 border-t border-zinc-800 flex justify-between items-baseline font-medium">
                  <span className="text-sm text-zinc-400">Total</span>
                  <span className="text-2xl text-white">₱{total.toFixed(2)}</span>
                </div>
              </div>

              <div className="p-6 bg-zinc-900/50">
                <div className="grid grid-cols-2 gap-3 mb-6">
                  {['GCash', 'Maya', 'Card', 'Cash'].map((method, idx) => (
                    <button key={method} className={`py-3 px-2 border border-zinc-800 ${idx === 0 ? 'bg-white text-black' : 'bg-zinc-900 text-white'} rounded-xl flex items-center justify-center hover:bg-zinc-800 hover:text-white transition-all`}>
                      <span className="text-xs font-medium">{method}</span>
                    </button>
                  ))}
                </div>
                <button 
                  onClick={handlePay}
                  className="w-full py-4 bg-white text-black rounded-xl font-medium text-sm hover:bg-zinc-200 transition-all active:scale-[0.98]"
                >
                  Pay with GCash
                </button>
              </div>
            </motion.div>
          )}

          {stage === 'loading' && (
            <motion.div key="loading" initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} className="p-12 flex flex-col items-center justify-center min-h-[400px] space-y-8 bg-zinc-900 w-full">
              <Loader2 className="w-10 h-10 text-white animate-spin" />
              <p className="text-sm font-medium text-zinc-400 text-center animate-pulse">{loadingMsg}</p>
            </motion.div>
          )}

          {stage === 'success' && (
            <motion.div key="success" initial={{ opacity: 0, scale: 0.9 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0 }} className="p-12 flex flex-col items-center justify-center min-h-[400px] space-y-6 bg-zinc-900 w-full">
              <div className="w-16 h-16 bg-green-500/10 border border-green-500/20 rounded-full flex items-center justify-center mb-2">
                <CheckCircle2 className="w-8 h-8 text-green-500" />
              </div>
              <h2 className="text-xl font-medium text-white">Done</h2>
              <p className="text-zinc-400 text-center text-sm">{successMsg}</p>
            </motion.div>
          )}

          {stage === 'receipt' && (
            <motion.div key="receipt" initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} className="min-h-[400px] flex flex-col bg-zinc-900 w-full">
              <div className="flex-1 p-8 space-y-6 relative text-zinc-300">
                
                <div className="text-center space-y-1 mb-8">
                  <h3 className="text-lg font-medium text-white">Receipt</h3>
                  <p className="text-zinc-500 text-xs">Customer Copy</p>
                </div>

                <div className="space-y-2 text-sm font-mono text-zinc-400">
                  <p>ID: {`TXN-${Math.random().toString(36).substr(2, 9).toUpperCase()}`}</p>
                  <p>DT: {new Date().toLocaleString()}</p>
                  <p>AC: {actionName}</p>
                </div>

                <div className="space-y-2 py-4 border-y border-zinc-800 border-dashed text-sm">
                  {fees.map((fee, idx) => (
                    <div key={idx} className="flex justify-between">
                      <span className="text-zinc-400">{fee.name}</span>
                      <span className="text-zinc-200">₱{fee.amount.toFixed(2)}</span>
                    </div>
                  ))}
                </div>

                <div className="flex justify-between items-end pt-2">
                  <span className="text-zinc-400 font-medium">Total</span>
                  <span className="text-white font-medium text-xl">₱{total.toFixed(2)}</span>
                </div>
              </div>
              
              <div className="p-6 bg-zinc-900/50 border-t border-zinc-800">
                <button 
                  onClick={() => onComplete(true)}
                  className="w-full py-3 bg-zinc-800 text-white font-medium rounded-xl transition-all hover:bg-zinc-700 active:scale-[0.98]"
                >
                  Done
                </button>
              </div>
            </motion.div>
          )}
        </AnimatePresence>
      </motion.div>
    </div>
  );
}
