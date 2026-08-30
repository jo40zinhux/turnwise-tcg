import { Module } from '@nestjs/common';
import { MercadoPagoModule } from '../mercadopago/mercadopago.module';
import { RegistrationsModule } from '../registrations/registrations.module';
import { StoreController } from './store.controller';
import { StoreService } from './store.service';

@Module({
  imports: [RegistrationsModule, MercadoPagoModule],
  controllers: [StoreController],
  providers: [StoreService],
})
export class StoreModule {}
