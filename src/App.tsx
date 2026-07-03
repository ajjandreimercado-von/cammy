/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import React, { useState } from 'react';
import { WalletProvider } from './contexts/WalletContext';
import { PaymentProvider } from './contexts/PaymentContext';
import { ShutterAnimation } from './components/ShutterAnimation';
import CameraView from './components/CameraView';
import GalleryView from './components/GalleryView';
import SettingsView from './components/SettingsView';
import { AnimatePresence, motion } from 'motion/react';

function AppContent() {
  const [showShutter, setShowShutter] = useState(true);
  const [currentView, setCurrentView] = useState('camera');

  if (showShutter) {
    return <ShutterAnimation onComplete={() => setShowShutter(false)} />;
  }

  return (
    <div className="w-full h-full bg-black text-white overflow-hidden relative flex flex-col font-sans">
      <AnimatePresence mode="wait">
        {currentView === 'camera' && (
          <motion.div 
            key="camera"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 1.05 }}
            transition={{ duration: 0.3 }}
            className="absolute inset-0"
          >
            <CameraView onNavigate={setCurrentView} />
          </motion.div>
        )}
        
        {currentView === 'gallery' && (
          <motion.div 
            key="gallery"
            initial={{ opacity: 0, x: -50 }}
            animate={{ opacity: 1, x: 0 }}
            exit={{ opacity: 0, x: -50 }}
            transition={{ duration: 0.3 }}
            className="absolute inset-0"
          >
            <GalleryView onNavigate={setCurrentView} />
          </motion.div>
        )}
        
        {currentView === 'settings' && (
          <motion.div 
            key="settings"
            initial={{ opacity: 0, x: 50 }}
            animate={{ opacity: 1, x: 0 }}
            exit={{ opacity: 0, x: 50 }}
            transition={{ duration: 0.3 }}
            className="absolute inset-0"
          >
            <SettingsView onNavigate={setCurrentView} />
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}

export default function App() {
  return (
    <WalletProvider>
      <PaymentProvider>
        <div className="min-h-[100dvh] bg-black flex items-center justify-center font-sans text-white w-full">
          <div className="w-full h-[100dvh] overflow-hidden relative sm:max-w-md sm:mx-auto bg-black sm:border-x sm:border-zinc-900">
            <AppContent />
          </div>
        </div>
      </PaymentProvider>
    </WalletProvider>
  );
}
