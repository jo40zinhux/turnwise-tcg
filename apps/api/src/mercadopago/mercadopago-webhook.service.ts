import { Injectable, Logger } from '@nestjs/common';
import { PaymentStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { RegistrationsService } from '../registrations/registrations.service';
import { MercadoPagoStoreService } from './mercadopago-store.service';

type MercadoPagoPayment = {
  id: number;
  status: string;
  external_reference?: string;
};

@Injectable()
export class MercadoPagoWebhookService {
  private readonly logger = new Logger(MercadoPagoWebhookService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly mpStore: MercadoPagoStoreService,
    private readonly registrations: RegistrationsService,
  ) {}

  async handleNotification(payload: {
    type?: string;
    action?: string;
    data?: { id?: string | number };
    user_id?: string | number;
  }) {
    const type = payload.type ?? '';
    const action = payload.action ?? '';
    if (type !== 'payment' && !action.includes('payment')) {
      return { ok: true, skipped: true };
    }

    const mpPaymentId = payload.data?.id;
    if (!mpPaymentId) {
      return { ok: true, skipped: true };
    }

    const sellerUserId = payload.user_id ? String(payload.user_id) : undefined;
    if (!sellerUserId) {
      this.logger.warn(`Webhook payment ${mpPaymentId} sem user_id`);
      return { ok: true, skipped: true };
    }

    const store = await this.prisma.store.findFirst({
      where: { mpUserId: sellerUserId },
    });
    if (!store?.mpAccessToken) {
      this.logger.warn(`Loja não encontrada para mpUserId ${sellerUserId}`);
      return { ok: true, skipped: true };
    }

    const accessToken = await this.mpStore.resolveAccessToken(store);
    const mpPayment = await this.fetchPayment(accessToken, String(mpPaymentId));
    if (!mpPayment.external_reference) {
      this.logger.warn(`Pagamento MP ${mpPaymentId} sem external_reference`);
      return { ok: true, skipped: true };
    }

    const payment = await this.prisma.payment.findFirst({
      where: { registrationId: mpPayment.external_reference },
    });
    if (!payment) {
      this.logger.warn(
        `Payment local não encontrado para registration ${mpPayment.external_reference}`,
      );
      return { ok: true, skipped: true };
    }

    const status = this.mapStatus(mpPayment.status);
    if (!status) {
      return { ok: true, skipped: true };
    }

    await this.registrations.applyNotification(payment.id, status);
    return { ok: true, status };
  }

  private async fetchPayment(
    accessToken: string,
    paymentId: string,
  ): Promise<MercadoPagoPayment> {
    const response = await fetch(
      `https://api.mercadopago.com/v1/payments/${paymentId}`,
      {
        headers: { Authorization: `Bearer ${accessToken}` },
      },
    );
    if (!response.ok) {
      throw new Error(`Falha ao consultar pagamento MP ${paymentId}`);
    }
    return (await response.json()) as MercadoPagoPayment;
  }

  private mapStatus(
    mpStatus: string,
  ): Extract<PaymentStatus, 'APPROVED' | 'FAILED' | 'CANCELLED'> | null {
    switch (mpStatus) {
      case 'approved':
        return PaymentStatus.APPROVED;
      case 'rejected':
        return PaymentStatus.FAILED;
      case 'cancelled':
        return PaymentStatus.CANCELLED;
      default:
        return null;
    }
  }
}
