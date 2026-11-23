import React from 'react';
import Image from 'next/image';
import { FiActivity, FiTrendingDown, FiCheck, FiFileText } from 'react-icons/fi';

const ClinicalHeroMockup: React.FC = () => {
    return (
        <div className="relative mt-12 md:mt-16 mx-auto z-10 max-w-sm sm:max-w-md w-full px-2">
            {/* Left Floating Badge */}
            <div className="hidden sm:flex absolute -left-12 top-24 z-20 bg-white/95 backdrop-blur-md px-4 py-2.5 rounded-2xl shadow-xl border border-slate-200/80 items-center gap-2.5 animate-bounce [animation-duration:3s]">
                <div className="w-8 h-8 rounded-full bg-emerald-50 text-emerald-600 flex items-center justify-center font-bold text-sm">
                    <FiCheck />
                </div>
                <div className="text-left">
                    <p className="text-xs font-bold text-slate-800">EADV / AAD Validated</p>
                    <p className="text-[10px] text-slate-500">Standardized Scoring</p>
                </div>
            </div>

            {/* Right Floating Badge */}
            <div className="hidden sm:flex absolute -right-12 bottom-32 z-20 bg-white/95 backdrop-blur-md px-4 py-2.5 rounded-2xl shadow-xl border border-slate-200/80 items-center gap-2.5 animate-bounce [animation-duration:3.5s]">
                <div className="w-8 h-8 rounded-full bg-sky-50 text-primary flex items-center justify-center font-bold text-sm">
                    <FiTrendingDown />
                </div>
                <div className="text-left">
                    <p className="text-xs font-bold text-slate-800">PASI-75 Reached</p>
                    <p className="text-[10px] text-emerald-600 font-semibold">-76.4% from Baseline</p>
                </div>
            </div>

            {/* Phone Device Frame */}
            <div className="relative mx-auto rounded-[42px] p-3.5 bg-slate-900 shadow-2xl shadow-slate-900/30 ring-1 ring-slate-800/80 max-w-[360px]">
                {/* Screen bezel */}
                <div className="relative bg-slate-50 rounded-[32px] overflow-hidden border border-slate-200/60 text-slate-800">
                    
                    {/* Top Status Bar */}
                    <div className="pt-3 px-6 pb-2 flex justify-between items-center text-[11px] font-semibold text-slate-500 bg-white">
                        <span>9:41</span>
                        {/* Dynamic Island */}
                        <div className="w-20 h-4 bg-slate-900 rounded-full mx-auto -mt-1"></div>
                        <span className="flex items-center gap-1">5G 100%</span>
                    </div>

                    {/* In-App Header */}
                    <div className="bg-white px-4 py-3 border-b border-slate-100 flex items-center justify-between">
                        <div className="flex items-center gap-2">
                            <div className="w-8 h-8 relative rounded-lg bg-sky-50 border border-sky-100 flex items-center justify-center overflow-hidden">
                                <Image
                                    src="/images/app-logo.png"
                                    alt="PAC Easy Logo"
                                    width={26}
                                    height={26}
                                    className="object-contain"
                                />
                            </div>
                            <div className="text-left">
                                <h4 className="text-xs font-bold text-slate-900 leading-tight">PAC Easy</h4>
                                <p className="text-[10px] text-slate-500">Patient: John D. (42M)</p>
                            </div>
                        </div>
                        <span className="px-2 py-0.5 rounded-full text-[10px] font-bold bg-sky-100 text-sky-800">
                            Week 12
                        </span>
                    </div>

                    {/* App Screen Content */}
                    <div className="p-3.5 space-y-3">

                        {/* PASI Score Hero Card */}
                        <div className="bg-gradient-to-br from-slate-900 to-slate-800 text-white rounded-2xl p-4 shadow-sm text-left">
                            <div className="flex items-center justify-between">
                                <span className="text-[11px] font-semibold text-slate-300 flex items-center gap-1.5">
                                    <FiActivity className="text-sky-400" /> PASI Total Score
                                </span>
                                <span className="px-2 py-0.5 bg-amber-500/20 border border-amber-400/40 text-amber-300 text-[10px] font-bold rounded-full">
                                    Moderate
                                </span>
                            </div>
                            <div className="mt-2 flex items-baseline gap-2">
                                <span className="text-3xl font-extrabold tracking-tight text-white">8.4</span>
                                <span className="text-xs text-slate-400">/ 72 max</span>
                                <span className="text-xs font-bold text-emerald-400 ml-auto flex items-center gap-0.5">
                                    <FiTrendingDown /> -62%
                                </span>
                            </div>
                            <div className="mt-3 grid grid-cols-4 gap-1.5 text-center text-[10px] bg-slate-800/80 p-2 rounded-xl border border-slate-700/50">
                                <div>
                                    <p className="text-slate-400">Head (0.1)</p>
                                    <p className="font-bold text-sky-300">1.2</p>
                                </div>
                                <div>
                                    <p className="text-slate-400">Arms (0.2)</p>
                                    <p className="font-bold text-sky-300">2.0</p>
                                </div>
                                <div>
                                    <p className="text-slate-400">Trunk (0.3)</p>
                                    <p className="font-bold text-sky-300">2.4</p>
                                </div>
                                <div>
                                    <p className="text-slate-400">Legs (0.4)</p>
                                    <p className="font-bold text-sky-300">2.8</p>
                                </div>
                            </div>
                        </div>

                        {/* BSA & DLQI Row */}
                        <div className="grid grid-cols-2 gap-2 text-left">
                            <div className="bg-white p-3 rounded-2xl border border-slate-200/80 shadow-2xs">
                                <span className="text-[10px] font-semibold text-slate-500">Body Surface (BSA)</span>
                                <p className="text-lg font-bold text-slate-900 mt-0.5">9.5%</p>
                                <div className="w-full bg-slate-100 rounded-full h-1.5 mt-2 overflow-hidden">
                                    <div className="bg-primary h-1.5 rounded-full" style={{ width: '35%' }}></div>
                                </div>
                                <span className="text-[9px] text-slate-500 mt-1 block">Rule of Nines</span>
                            </div>
                            <div className="bg-white p-3 rounded-2xl border border-slate-200/80 shadow-2xs">
                                <span className="text-[10px] font-semibold text-slate-500">Quality of Life (DLQI)</span>
                                <p className="text-lg font-bold text-slate-900 mt-0.5">4 <span className="text-[10px] text-slate-400 font-normal">/ 30</span></p>
                                <div className="w-full bg-slate-100 rounded-full h-1.5 mt-2 overflow-hidden">
                                    <div className="bg-emerald-500 h-1.5 rounded-full" style={{ width: '15%' }}></div>
                                </div>
                                <span className="text-[9px] text-emerald-600 font-semibold mt-1 block">Small effect</span>
                            </div>
                        </div>

                        {/* Milestone Timeline Card */}
                        <div className="bg-white p-3 rounded-2xl border border-slate-200/80 shadow-2xs text-left">
                            <div className="flex items-center justify-between mb-2">
                                <span className="text-[11px] font-bold text-slate-800">Visit Progression</span>
                                <span className="text-[9px] text-slate-500 font-medium">Secukinumab 300mg</span>
                            </div>
                            <div className="flex items-center justify-between text-center pt-1">
                                <div className="flex flex-col items-center">
                                    <span className="text-[9px] text-slate-500">Baseline</span>
                                    <span className="text-xs font-bold text-slate-800">22.4</span>
                                </div>
                                <span className="text-slate-300 text-xs">→</span>
                                <div className="flex flex-col items-center">
                                    <span className="text-[9px] text-slate-500">Week 4</span>
                                    <span className="text-xs font-bold text-slate-800">14.8</span>
                                </div>
                                <span className="text-slate-300 text-xs">→</span>
                                <div className="flex flex-col items-center">
                                    <span className="text-[9px] text-sky-600 font-bold">Week 12</span>
                                    <span className="text-xs font-extrabold text-primary">8.4</span>
                                </div>
                            </div>
                        </div>

                        {/* Action button */}
                        <button className="w-full py-2.5 bg-primary text-white rounded-xl text-xs font-bold shadow-xs hover:bg-secondary transition-colors flex items-center justify-center gap-1.5">
                            <FiFileText /> Generate Clinical Summary
                        </button>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default ClinicalHeroMockup;
