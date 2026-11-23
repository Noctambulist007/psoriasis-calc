import React from "react";
import { FiCheckCircle, FiShield, FiFileText, FiAward } from "react-icons/fi";

const clinicalStandards = [
    {
        name: "EADV Guidelines",
        desc: "European Consensus Rules",
        icon: <FiAward className="text-primary text-2xl" />
    },
    {
        name: "AAD Validated",
        desc: "Psoriasis Severity Benchmarks",
        icon: <FiCheckCircle className="text-primary text-2xl" />
    },
    {
        name: "DLQI Scale (0-30)",
        desc: "Validated Quality of Life Metrics",
        icon: <FiFileText className="text-primary text-2xl" />
    },
    {
        name: "HIPAA / Encrypted",
        desc: "Practitioner-Isolated Storage",
        icon: <FiShield className="text-primary text-2xl" />
    }
];

const Logos: React.FC = () => {
    return (
        <section id="standards" className="py-16 px-5 bg-hero-background border-y border-slate-100">
            <p className="text-center text-sm font-semibold uppercase tracking-wider text-slate-500 mb-8">
                Engineered In Accordance With Global Dermatology Consensus & Evidence-Based Protocols
            </p>
            <div className="max-w-6xl mx-auto grid grid-cols-2 md:grid-cols-4 gap-6">
                {clinicalStandards.map((item, index) => (
                    <div
                        key={index}
                        className="flex items-center gap-3 bg-white p-4 rounded-xl shadow-xs border border-slate-200/80 hover:border-primary/50 transition-colors"
                    >
                        <div className="p-2.5 bg-sky-50 rounded-lg shrink-0">
                            {item.icon}
                        </div>
                        <div>
                            <h4 className="text-sm font-bold text-slate-800 leading-tight">{item.name}</h4>
                            <p className="text-xs text-slate-500 mt-0.5">{item.desc}</p>
                        </div>
                    </div>
                ))}
            </div>
        </section>
    );
};

export default Logos;