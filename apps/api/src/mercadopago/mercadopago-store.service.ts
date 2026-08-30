import { Injectable } from '@nestjs/common';
import { Store } from '@prisma/client';
import { DomainError } from '../common/domain-error';
import { PrismaService } from '../prisma/prisma.service';
import { MercadoPagoOAuthService } from './mercadopago-oauth.service';

export type StoreMercadoPagoStatus = {
  configured: boolean;
  connected: boolean;
  mpUserId?: string;
  connectedAt?: string;
  tokenExpiresAt?: string;
};

@Injectable()
export class MercadoPagoStoreService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly oauth: MercadoPagoOAuthService,
  ) {}

  status(store: Store): StoreMercadoPagoStatus {
    return {
      configured: this.oauth.isConfigured(),
      connected: Boolean(store.mpAccessToken && store.mpConnectedAt),
      mpUserId: store.mpUserId ?? undefined,
      connectedAt: store.mpConnectedAt?.toISOString(),
      tokenExpiresAt: store.mpTokenExpiresAt?.toISOString(),
    };
  }

  async resolveAccessToken(store: Store): Promise<string> {
    if (!store.mpAccessToken || !store.mpRefreshToken) {
      throw new DomainError(
        'Esta loja ainda não conectou o Mercado Pago.',
        'MP_NOT_CONNECTED',
        422,
      );
    }

    const expiresAt = store.mpTokenExpiresAt?.getTime() ?? 0;
    const refreshBeforeMs = 5 * 60 * 1000;
    if (Date.now() < expiresAt - refreshBeforeMs) {
      return store.mpAccessToken;
    }

    const tokens = await this.oauth.refreshAccessToken(store.mpRefreshToken);
    await this.prisma.store.update({
      where: { id: store.id },
      data: {
        mpUserId: tokens.userId,
        mpPublicKey: tokens.publicKey,
        mpAccessToken: tokens.accessToken,
        mpRefreshToken: tokens.refreshToken,
        mpTokenExpiresAt: tokens.expiresAt,
      },
    });
    return tokens.accessToken;
  }

  async disconnect(storeId: string) {
    await this.prisma.store.update({
      where: { id: storeId },
      data: {
        mpUserId: null,
        mpPublicKey: null,
        mpAccessToken: null,
        mpRefreshToken: null,
        mpTokenExpiresAt: null,
        mpConnectedAt: null,
      },
    });
  }
}
