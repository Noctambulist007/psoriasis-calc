import { FiCheckSquare, FiAward, FiUsers } from "react-icons/fi";
import { IStats } from "@/types";

export const stats: IStats[] = [
    {
        title: "4 Core",
        icon: <FiCheckSquare size={34} className="text-primary" />,
        description: "Standardized Calculators: PASI, BSA, PGA, and DLQI in one unified clinical workflow."
    },
    {
        title: "100%",
        icon: <FiAward size={34} className="text-primary" />,
        description: "Validated against international EADV and AAD psoriasis assessment formulas and protocols."
    },
    {
        title: "Milestone",
        icon: <FiUsers size={34} className="text-primary" />,
        description: "Longitudinal tracking from Baseline to Week 16+ with automated PASI 75/90/100 response rates."
    }
];