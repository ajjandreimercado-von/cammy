import React, { useState, useRef, useEffect } from 'react';
import { Image as ImageIcon, Settings, RefreshCcw, Zap, ZapOff } from 'lucide-react';
import { usePayment } from '../contexts/PaymentContext';
import { useWallet } from '../contexts/WalletContext';

export default function CameraView({ onNavigate }: { onNavigate: (view: string) => void }) {
  const { requestPayment } = usePayment();
  const { addReceipt } = useWallet();
  const [flash, setFlash] = useState(false);
  
  const videoRef = useRef<HTMLVideoElement>(null);

  useEffect(() => {
    // Try to get camera feed
    navigator.mediaDevices.getUserMedia({ video: { facingMode: 'environment' } })
      .then(stream => {
        if (videoRef.current) {
          videoRef.current.srcObject = stream;
        }
      })
      .catch(console.error);
  }, []);

  const handleCapture = async () => {
    const paid = await requestPayment("Capture Photo", 38);
    if (paid) {
      // Simulate taking a photo
      addReceipt({
        id: `IMG-${Math.random().toString(36).substr(2, 6).toUpperCase()}`,
        action: "Photo",
        amount: 0,
        fee: 0,
        total: 0,
        date: new Date().toLocaleTimeString()
      });
      
      // visual flash effect could be added here
      const el = document.createElement('div');
      el.className = 'fixed inset-0 bg-white z-[200] pointer-events-none transition-opacity duration-300';
      document.body.appendChild(el);
      setTimeout(() => { el.style.opacity = '0'; }, 50);
      setTimeout(() => { document.body.removeChild(el); }, 350);
    }
  };

  const handleGallery = async () => {
    const paid = await requestPayment("Gallery Access", 25);
    if (paid) {
      onNavigate('gallery');
    }
  };

  const handleSettings = async () => {
    const paid = await requestPayment("Settings Access", 14);
    if (paid) {
      onNavigate('settings');
    }
  };

  const handleSwitchCamera = async () => {
    const paid = await requestPayment("Front Camera Unlock", 12);
    if (paid) {
      // Switch camera logic would go here
    }
  };

  const handleFlash = async () => {
    const paid = await requestPayment("Flash Activation", 5);
    if (paid) {
      setFlash(!flash);
    }
  };

  return (
    <div className="relative w-full h-full bg-black overflow-hidden flex flex-col font-sans z-10">
       <header className="px-6 py-6 flex items-center justify-between z-30 absolute top-0 left-0 right-0 bg-gradient-to-b from-black/60 to-transparent">
         <div className="flex items-center gap-3">
           <div className="flex flex-col">
             <h1 className="text-xl font-medium tracking-wide text-white">Cammy</h1>
           </div>
         </div>
       </header>

       {/* Camera Feed */}
       <div className="flex-1 relative flex items-center justify-center bg-black z-10 w-full h-full">
         <div className="w-full h-full bg-black overflow-hidden relative">
           <video ref={videoRef} autoPlay playsInline muted className="absolute inset-0 w-full h-full object-cover" />
           
           {!videoRef.current?.srcObject && (
             <div className="absolute inset-0 flex flex-col items-center justify-center bg-zinc-900 text-white text-center px-6">
               <span className="font-medium text-sm text-zinc-400">Camera Feed Unavailable</span>
             </div>
           )}

           {/* Camera Grid Lines (Optional standard camera feature) */}
           <div className="absolute inset-0 pointer-events-none grid grid-cols-3 grid-rows-3 opacity-30">
             <div className="border-b border-r border-white"></div>
             <div className="border-b border-r border-white"></div>
             <div className="border-b border-white"></div>
             <div className="border-b border-r border-white"></div>
             <div className="border-b border-r border-white"></div>
             <div className="border-b border-white"></div>
             <div className="border-r border-white"></div>
             <div className="border-r border-white"></div>
             <div className=""></div>
           </div>
         </div>
       </div>

       {/* Main Controls */}
       <footer className="absolute bottom-0 left-0 right-0 h-32 flex items-center justify-between px-10 bg-black/60 backdrop-blur-md z-30 pb-safe">
         <button onClick={handleGallery} className="w-12 h-12 rounded-full bg-zinc-800/80 flex items-center justify-center active:scale-95 transition-all text-white backdrop-blur">
           <ImageIcon size={20} strokeWidth={2} />
         </button>
         
         <div className="relative flex items-center justify-center">
           <button onClick={handleCapture} className="w-16 h-16 bg-white rounded-full flex items-center justify-center shadow-lg active:scale-90 transition-all z-10 ring-4 ring-white/30 hover:bg-zinc-200">
             <div className="w-14 h-14 bg-white rounded-full border border-zinc-200" />
           </button>
         </div>
         
         <button onClick={handleSettings} className="w-12 h-12 rounded-full bg-zinc-800/80 flex items-center justify-center active:scale-95 transition-all text-white backdrop-blur">
           <Settings size={20} strokeWidth={2} />
         </button>
       </footer>
    </div>
  );
}
