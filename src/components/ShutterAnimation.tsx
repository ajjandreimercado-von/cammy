import { motion, AnimatePresence } from 'motion/react';
import React, { useEffect, useState } from 'react';

export const ShutterAnimation: React.FC<{ onComplete: () => void }> = ({ onComplete }) => {
  const [stage, setStage] = useState<'closed' | 'logo' | 'open'>('closed');

  useEffect(() => {
    const t1 = setTimeout(() => setStage('logo'), 200);
    const t2 = setTimeout(() => setStage('open'), 1000);
    const t3 = setTimeout(() => onComplete(), 1400);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
      clearTimeout(t3);
    };
  }, [onComplete]);

  return (
    <AnimatePresence>
      {stage !== 'open' && (
        <motion.div
          initial={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          transition={{ duration: 0.4, ease: "easeInOut" }}
          className="fixed inset-0 z-[100] flex items-center justify-center bg-black overflow-hidden"
        >
          <AnimatePresence>
            {stage === 'logo' && (
              <motion.div
                initial={{ opacity: 0, scale: 0.95 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 1.05 }}
                transition={{ duration: 0.4, ease: 'easeOut' }}
                className="z-10 flex flex-col items-center justify-center text-white"
              >
                <div className="w-16 h-16 mb-4 border border-zinc-800 rounded-full flex items-center justify-center bg-zinc-900">
                  <div className="w-6 h-6 border-2 border-zinc-500 rounded-full" />
                </div>
                <h1 className="text-xl font-medium tracking-wide">Cammy</h1>
              </motion.div>
            )}
          </AnimatePresence>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

