import React from 'react';
import { FiActivity, FiTrendingDown, FiCheck, FiFileText, FiAward } from 'react-icons/fi';

interface Props {
    index: number;
}

export const ClinicalBenefitVisual: React.FC<Props> = ({ index }) => {
    if (index === 0) {
        // Visual for Precision PASI & BSA Calculator
        return (
            <div className="w-full max-w-md bg-white rounded-3xl p-6 shadow-xl border border-slate-200/80 text-slate-800">
                <div className="flex items-center justify-between pb-4 border-b border-slate-100">
                    <div className="flex items-center gap-2">
                        <span className="p-2 bg-sky-50 text-primary rounded-xl">
                            <FiActivity className="text-xl" />
                        </span>
                        <div>
                            <h4 className="text-sm font-bold text-slate-900">Regional PASI Calculator</h4>
                            <p className="text-[11px] text-slate-500">Validated Regional Weighting</p>
                        </div>
                    </div>
                    <span className="px-2.5 py-1 bg-emerald-50 text-emerald-700 text-xs font-bold rounded-full border border-emerald-200/60">
                        Active Calc
                    </span>
                </div>

                {/* Regional Rows */}
                <div className="mt-4 space-y-3">
                    {[
                        { region: 'Head & Neck', factor: '0.1', erythema: 2, induration: 1, scaling: 2, score: '1.2' },
                        { region: 'Upper Extremities', factor: '0.2', erythema: 3, induration: 2, scaling: 2, score: '2.8' },
                        { region: 'Trunk (Back & Front)', factor: '0.3', erythema: 2, induration: 3, scaling: 2, score: '3.6' },
                        { region: 'Lower Extremities', factor: '0.4', erythema: 3, induration: 3, scaling: 3, score: '5.2' },
                    ].map((row, i) => (
                        <div key={i} className="p-3 bg-slate-50 rounded-xl border border-slate-100 flex items-center justify-between text-xs">
                            <div>
                                <p className="font-bold text-slate-800">{row.region}</p>
                                <p className="text-[10px] text-slate-500">Weight: {row.factor} × (E:{row.erythema} + I:{row.induration} + S:{row.scaling})</p>
                            </div>
                            <div className="text-right">
                                <span className="text-sm font-extrabold text-primary">{row.score}</span>
                            </div>
                        </div>
                    ))}
                </div>

                {/* Score Summary Box */}
                <div className="mt-4 p-3.5 bg-gradient-to-r from-sky-50 to-blue-50/80 rounded-2xl border border-sky-200/60 flex items-center justify-between">
                    <div>
                        <span className="text-xs text-slate-500 font-semibold">Total Calculated PASI</span>
                        <p className="text-2xl font-black text-slate-900">12.8 <span className="text-xs font-semibold text-amber-600 bg-amber-100 px-2 py-0.5 rounded-full ml-1">Moderate</span></p>
                    </div>
                    <div className="text-right">
                        <span className="text-xs text-slate-500 font-semibold">Total BSA</span>
                        <p className="text-xl font-bold text-primary">14.0%</p>
                    </div>
                </div>
            </div>
        );
    }

    if (index === 1) {
        // Visual for Longitudinal Patient Milestone Tracking
        return (
            <div className="w-full max-w-md bg-white rounded-3xl p-6 shadow-xl border border-slate-200/80 text-slate-800">
                <div className="flex items-center justify-between pb-4 border-b border-slate-100">
                    <div className="flex items-center gap-2">
                        <span className="p-2 bg-emerald-50 text-emerald-600 rounded-xl">
                            <FiTrendingDown className="text-xl" />
                        </span>
                        <div>
                            <h4 className="text-sm font-bold text-slate-900">Milestone Response Tracker</h4>
                            <p className="text-[11px] text-slate-500">Longitudinal Biologic Response</p>
                        </div>
                    </div>
                    <span className="px-2.5 py-1 bg-sky-50 text-sky-700 text-xs font-bold rounded-full border border-sky-200/60">
                        PASI-75 Achieved
                    </span>
                </div>

                {/* Timeline Visits */}
                <div className="mt-4 space-y-3">
                    {[
                        { milestone: 'Baseline', date: 'Jan 15', score: '24.2', bsa: '28%', status: 'Severe', color: 'bg-rose-100 text-rose-700' },
                        { milestone: 'Week 4 Follow-up', date: 'Feb 12', score: '16.8', bsa: '19%', status: '-30.5%', color: 'bg-amber-100 text-amber-700' },
                        { milestone: 'Week 8 Follow-up', date: 'Mar 12', score: '9.4', bsa: '11%', status: 'PASI 50', color: 'bg-sky-100 text-sky-700' },
                        { milestone: 'Week 12 Milestone', date: 'Apr 09', score: '4.8', bsa: '5%', status: 'PASI 75 (Clear)', color: 'bg-emerald-100 text-emerald-700 font-bold' },
                    ].map((visit, i) => (
                        <div key={i} className="p-3 bg-slate-50 rounded-xl border border-slate-100 flex items-center justify-between text-xs">
                            <div className="flex items-center gap-2.5">
                                <div className="w-2.5 h-2.5 rounded-full bg-primary ring-4 ring-sky-100"></div>
                                <div>
                                    <p className="font-bold text-slate-800">{visit.milestone}</p>
                                    <p className="text-[10px] text-slate-500">{visit.date} • BSA: {visit.bsa}</p>
                                </div>
                            </div>
                            <div className="flex items-center gap-2">
                                <span className="font-bold text-slate-800">{visit.score}</span>
                                <span className={`text-[10px] px-2 py-0.5 rounded-md ${visit.color}`}>{visit.status}</span>
                            </div>
                        </div>
                    ))}
                </div>

                {/* Biologic Response Banner */}
                <div className="mt-4 p-3 bg-emerald-50 rounded-2xl border border-emerald-200/80 flex items-center gap-3">
                    <div className="w-8 h-8 rounded-full bg-emerald-500 text-white flex items-center justify-center shrink-0">
                        <FiCheck />
                    </div>
                    <div>
                        <p className="text-xs font-bold text-emerald-900">Treatment Objective Met</p>
                        <p className="text-[11px] text-emerald-700">-80.1% PASI reduction by Week 12 milestone.</p>
                    </div>
                </div>
            </div>
        );
    }

    // Visual for Holistic Assessment & Clinical Reports
    return (
        <div className="w-full max-w-md bg-white rounded-3xl p-6 shadow-xl border border-slate-200/80 text-slate-800">
            <div className="flex items-center justify-between pb-4 border-b border-slate-100">
                <div className="flex items-center gap-2">
                    <span className="p-2 bg-purple-50 text-purple-600 rounded-xl">
                        <FiFileText className="text-xl" />
                    </span>
                    <div>
                        <h4 className="text-sm font-bold text-slate-900">Clinical Assessment Report</h4>
                        <p className="text-[11px] text-slate-500">Official Consultation Export</p>
                    </div>
                </div>
                <span className="px-2.5 py-1 bg-slate-100 text-slate-700 text-xs font-bold rounded-full">
                    PDF Ready
                </span>
            </div>

            {/* Assessment Scores Grid */}
            <div className="mt-4 grid grid-cols-2 gap-3">
                <div className="p-3.5 bg-slate-50 rounded-2xl border border-slate-100">
                    <p className="text-[10px] text-slate-500 font-semibold uppercase tracking-wider">PASI Score</p>
                    <p className="text-xl font-black text-slate-900 mt-0.5">6.2</p>
                    <p className="text-[10px] text-emerald-600 font-semibold mt-1">Mild Severity</p>
                </div>
                <div className="p-3.5 bg-slate-50 rounded-2xl border border-slate-100">
                    <p className="text-[10px] text-slate-500 font-semibold uppercase tracking-wider">DLQI Score</p>
                    <p className="text-xl font-black text-slate-900 mt-0.5">3 <span className="text-xs text-slate-400 font-normal">/30</span></p>
                    <p className="text-[10px] text-emerald-600 font-semibold mt-1">Minimal Impact</p>
                </div>
                <div className="p-3.5 bg-slate-50 rounded-2xl border border-slate-100">
                    <p className="text-[10px] text-slate-500 font-semibold uppercase tracking-wider">Physician Global (PGA)</p>
                    <p className="text-base font-bold text-slate-900 mt-0.5">1 - Almost Clear</p>
                    <p className="text-[10px] text-slate-500 mt-1">5-point validated scale</p>
                </div>
                <div className="p-3.5 bg-slate-50 rounded-2xl border border-slate-100">
                    <p className="text-[10px] text-slate-500 font-semibold uppercase tracking-wider">NAPSI (Nail)</p>
                    <p className="text-base font-bold text-slate-900 mt-0.5">0 - Clear</p>
                    <p className="text-[10px] text-emerald-600 font-semibold mt-1">No nail bed involvement</p>
                </div>
            </div>

            {/* Practitioner Signature & Export */}
            <div className="mt-4 p-3.5 bg-slate-50 rounded-2xl border border-slate-200/60 flex items-center justify-between">
                <div className="flex items-center gap-2">
                    <FiAward className="text-primary text-lg" />
                    <div>
                        <p className="text-xs font-bold text-slate-900">Dr. Sarah Jenkins, MD</p>
                        <p className="text-[10px] text-slate-500">Board Certified Dermatologist</p>
                    </div>
                </div>
                <button className="px-3 py-1.5 bg-primary text-white rounded-lg text-xs font-bold shadow-xs hover:bg-secondary transition-colors">
                    Export Report
                </button>
            </div>
        </div>
    );
};
