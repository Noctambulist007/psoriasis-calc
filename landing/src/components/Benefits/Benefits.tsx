import BenefitSection from "./BenefitSection"
import { benefits } from "@/data/benefits"

const Benefits: React.FC = () => {
    return (
        <div id="benefits" className="pt-8">
            <h2 className="sr-only">Clinical Features</h2>
            {benefits.map((item, index) => {
                return (
                    <BenefitSection
                        key={index}
                        index={index}
                        benefit={item}
                        imageAtRight={index % 2 !== 0}
                    />
                );
            })}
        </div>
    )
}

export default Benefits;