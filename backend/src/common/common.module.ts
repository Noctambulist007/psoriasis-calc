import { Global, Module } from '@nestjs/common';
import { BsaCalculatorService } from './services/bsa-calculator.service';
import { PasiCalculatorService } from './services/pasi-calculator.service';
import { NapsiCalculatorService } from './services/napsi-calculator.service';
import { ComorbidityEngineService } from './services/comorbidity-engine.service';

@Global()
@Module({
  providers: [
    BsaCalculatorService,
    PasiCalculatorService,
    NapsiCalculatorService,
    ComorbidityEngineService,
  ],
  exports: [
    BsaCalculatorService,
    PasiCalculatorService,
    NapsiCalculatorService,
    ComorbidityEngineService,
  ],
})
export class CommonModule {}
