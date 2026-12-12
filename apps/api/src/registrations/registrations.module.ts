import { Module, forwardRef } from '@nestjs/common';
import { MercadoPagoModule } from '../mercadopago/mercadopago.module';
import { RegistrationsController } from './registrations.controller';
import { RegistrationsService } from './registrations.service';

@Module({
  imports: [forwardRef(() => MercadoPagoModule)],
  controllers: [RegistrationsController],
  providers: [RegistrationsService],
  exports: [RegistrationsService],
})
export class RegistrationsModule {}
