import React from 'react';
import { ArrowLeft, Volume2, Moon, Bell, LogOut } from 'lucide-react';
import { usePayment } from '../contexts/PaymentContext';

export default function SettingsView({ onNavigate }: { onNavigate: (view: string) => void }) {
  const { requestPayment } = usePayment();

  const handleBack = () => {
    onNavigate('camera');
  };

  const handleSettingClick = async (name: string, fee: number) => {
    await requestPayment(name, fee);
  };

  const handleExit = async () => {
    const paid = await requestPayment("Sign Out Fee", 10);
    if (paid) {
      alert("You can't actually leave. Thanks for the money!");
    }
  };

  return (
    <div className="w-full h-full bg-black text-white flex flex-col font-sans relative z-10">
      <div className="h-16 px-6 flex items-center justify-between sticky top-0 bg-black/80 backdrop-blur-md z-10">
        <button onClick={handleBack} className="w-10 h-10 -ml-2 flex items-center justify-center rounded-full hover:bg-zinc-900 transition-colors text-white">
          <ArrowLeft size={24} strokeWidth={2} />
        </button>
        <h2 className="text-lg font-medium text-white">Settings</h2>
        <div className="w-10" />
      </div>

      <div className="flex-1 overflow-y-auto p-4 space-y-6 pb-20">
        {/* Preferences */}
        <div>
          <h3 className="text-xs font-semibold text-zinc-500 uppercase tracking-wider mb-3 px-2">Preferences</h3>
          <div className="space-y-2 bg-zinc-900 rounded-2xl p-2 overflow-hidden">
            <button onClick={() => handleSettingClick("Sound License", 4)} className="w-full p-3 hover:bg-zinc-800 rounded-xl flex items-center justify-between transition-colors">
              <div className="flex items-center space-x-4 text-white">
                <Volume2 size={20} strokeWidth={2} className="text-zinc-400" />
                <span className="text-sm font-medium">Sound</span>
              </div>
            </button>
            
            <button onClick={() => handleSettingClick("Dark Mode Theme Package", 21)} className="w-full p-3 hover:bg-zinc-800 rounded-xl flex items-center justify-between transition-colors">
              <div className="flex items-center space-x-4 text-white">
                <Moon size={20} strokeWidth={2} className="text-zinc-400" />
                <span className="text-sm font-medium">Dark Mode</span>
              </div>
            </button>
            
            <button onClick={() => handleSettingClick("Notification Tax", 7)} className="w-full p-3 hover:bg-zinc-800 rounded-xl flex items-center justify-between transition-colors">
              <div className="flex items-center space-x-4 text-white">
                <Bell size={20} strokeWidth={2} className="text-zinc-400" />
                <span className="text-sm font-medium">Notifications</span>
              </div>
            </button>
          </div>
        </div>

        {/* Exit */}
        <div className="pt-4 pb-4">
          <button onClick={handleExit} className="w-full py-4 text-red-500 hover:bg-red-500/10 rounded-2xl flex items-center justify-center space-x-2 font-medium text-sm transition-colors">
            <LogOut size={20} strokeWidth={2} />
            <span>Sign Out</span>
          </button>
        </div>
        
        <div className="pb-12 text-center">
          <p className="text-zinc-700 text-xs font-medium">v1.0.0</p>
        </div>
      </div>
    </div>
  );
}
