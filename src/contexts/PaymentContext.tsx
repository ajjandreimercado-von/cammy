import React, { createContext, useContext, useState, useCallback } from 'react';
import PaymentModal from '../components/PaymentModal';

interface PaymentContextType {
  requestPayment: (actionName: string, baseFee: number) => Promise<boolean>;
}

const PaymentContext = createContext<PaymentContextType | undefined>(undefined);

export const PaymentProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [isOpen, setIsOpen] = useState(false);
  const [currentRequest, setCurrentRequest] = useState<{
    actionName: string;
    baseFee: number;
    resolve: (value: boolean) => void;
  } | null>(null);

  const requestPayment = useCallback((actionName: string, baseFee: number) => {
    return new Promise<boolean>((resolve) => {
      setCurrentRequest({ actionName, baseFee, resolve });
      setIsOpen(true);
    });
  }, []);

  const handleComplete = (success: boolean) => {
    if (currentRequest) {
      currentRequest.resolve(success);
    }
    setIsOpen(false);
    setCurrentRequest(null);
  };

  return (
    <PaymentContext.Provider value={{ requestPayment }}>
      {children}
      {isOpen && currentRequest && (
        <PaymentModal 
          actionName={currentRequest.actionName} 
          baseFee={currentRequest.baseFee} 
          onComplete={handleComplete} 
        />
      )}
    </PaymentContext.Provider>
  );
};

export const usePayment = () => {
  const context = useContext(PaymentContext);
  if (!context) throw new Error("usePayment must be used within PaymentProvider");
  return context;
};
