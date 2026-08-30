import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { DomainError } from '../common/domain-error';

export type CreatePreferenceInput = {
  accessToken: string;
  title: string;
  amountCents: number;
  externalReference: string;
  payerEmail: string;
  notificationUrl: string;
  successUrl: string;
  failureUrl: string;
  pendingUrl: string;
};

export type MercadoPagoPreference = {
  id: string;
  initPoint: string;
};

@Injectable()
export class MercadoPagoCheckoutService {
  constructor(private readonly config: ConfigService) {}

  async createPreference(
    input: CreatePreferenceInput,
  ): Promise<MercadoPagoPreference> {
    const response = await fetch('https://api.mercadopago.com/checkout/preferences', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${input.accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        items: [
          {
            title: input.title,
            quantity: 1,
            unit_price: input.amountCents / 100,
            currency_id: 'BRL',
          },
        ],
        payer: { email: input.payerEmail },
        external_reference: input.externalReference,
        notification_url: input.notificationUrl,
        statement_descriptor: 'TURNWISE',
        back_urls: {
          success: input.successUrl,
          failure: input.failureUrl,
          pending: input.pendingUrl,
        },
        auto_return: 'approved',
      }),
    });

    if (!response.ok) {
      throw new DomainError(
        'Não foi possível iniciar o checkout Mercado Pago.',
        'MP_CHECKOUT_FAILED',
      );
    }

    const payload = (await response.json()) as {
      id: string;
      init_point: string;
      sandbox_init_point?: string;
    };

    const useSandbox = this.config.get('MP_USE_SANDBOX') === 'true';
    const initPoint =
      useSandbox && payload.sandbox_init_point
        ? payload.sandbox_init_point
        : payload.init_point;

    return { id: payload.id, initPoint };
  }
}
