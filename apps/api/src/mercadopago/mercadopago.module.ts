import { Module, forwardRef } from '@nestjs/common';
import { RegistrationsModule } from '../registrations/registrations.module';
import { MercadoPagoCheckoutService } from './mercadopago-checkout.service';
import { MercadoPagoController } from './mercadopago.controller';
import { MercadoPagoOAuthService } from './mercadopago-oauth.service';
import { MercadoPagoStoreService } from './mercadopago-store.service';
import { MercadoPagoWebhookService } from './mercadopago-webhook.service';

@Module({
  imports: [forwardRef(() => RegistrationsModule)],
  providers: [
    MercadoPagoOAuthService,
    MercadoPagoCheckoutService,
    MercadoPagoStoreService,
    MercadoPagoWebhookService,
  ],
  controllers: [MercadoPagoController],
  exports: [
    MercadoPagoOAuthService,
    MercadoPagoCheckoutService,
    MercadoPagoStoreService,
  ],
})
export class MercadoPagoModule {}
