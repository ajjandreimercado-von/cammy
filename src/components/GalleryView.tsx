import React from 'react';
import { ArrowLeft, Trash2, Receipt as ReceiptIcon } from 'lucide-react';
import { usePayment } from '../contexts/PaymentContext';
import { useWallet } from '../contexts/WalletContext';

export default function GalleryView({ onNavigate }: { onNavigate: (view: string) => void }) {
  const { requestPayment } = usePayment();
  const { receipts, removeReceipt } = useWallet();

  const handleBack = async () => {
    onNavigate('camera');
  };

  const handleDelete = async (id: string) => {
    const paid = await requestPayment("Trash Disposal", 8);
    if (paid) {
      removeReceipt(id);
    }
  };

  return (
    <div className="w-full h-full bg-black text-white flex flex-col font-sans relative z-10">
      <div className="h-16 px-6 flex items-center justify-between sticky top-0 bg-black/80 backdrop-blur-md z-10">
        <button onClick={handleBack} className="w-10 h-10 -ml-2 flex items-center justify-center rounded-full hover:bg-zinc-900 transition-colors">
          <ArrowLeft size={24} strokeWidth={2} className="text-white" />
        </button>
        <h2 className="text-lg font-medium text-white">Gallery</h2>
        <div className="w-10" />
      </div>

      <div className="flex-1 p-4 overflow-y-auto pb-32">
         {receipts.length === 0 ? (
           <div className="h-full flex flex-col items-center justify-center space-y-4 pb-20 opacity-50">
             <ReceiptIcon className="text-white" size={32} strokeWidth={1.5} />
             <p className="text-white text-sm">No photos found</p>
           </div>
         ) : (
           <div className="space-y-4">
             <div className="grid grid-cols-3 gap-1">
               {receipts.map((r, i) => (
                 <div key={r.id} className="aspect-square bg-zinc-900 relative group overflow-hidden">
                   <div className="absolute inset-0 flex flex-col items-center justify-center p-2 text-center text-zinc-500 opacity-50 group-hover:opacity-100 transition-opacity">
                      <p className="text-[10px] uppercase truncate w-full">{r.action}</p>
                   </div>
                   <button onClick={() => handleDelete(r.id)} className="absolute top-1 right-1 p-1.5 bg-black/50 text-white rounded-full opacity-0 group-hover:opacity-100 transition-opacity">
                     <Trash2 size={12} strokeWidth={2} />
                   </button>
                 </div>
               ))}
             </div>
           </div>
         )}
      </div>
    </div>
  );
}
