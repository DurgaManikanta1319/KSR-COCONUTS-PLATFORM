'use client';

import React from 'react';
import { Navbar } from '@/components/Navbar';
import { Footer } from '@/components/Footer';

interface SubpageLayoutProps {
  children: React.ReactNode;
}

export const SubpageLayout: React.FC<SubpageLayoutProps> = ({ children }) => {
  return (
    <div className="min-h-screen flex flex-col bg-bg-base text-text-base">
      <Navbar solid />
      <main className="flex-grow pt-20">{children}</main>
      <Footer />
    </div>
  );
};
