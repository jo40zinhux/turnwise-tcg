import { Body, Controller, Get, Post, Query, Res } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Response } from 'express';
import { DomainError } from '../common/domain-error';
import { PrismaService } from '../prisma/prisma.service';
import { MercadoPagoOAuthService } from './mercadopago-oauth.service';
import { MercadoPagoWebhookService } from './mercadopago-webhook.service';

@Controller('mercadopago')
export class MercadoPagoController {
  constructor(
    private readonly oauth: MercadoPagoOAuthService,
    private readonly webhooks: MercadoPagoWebhookService,
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
  ) {}

  @Get('oauth/callback')
  async oauthCallback(
    @Query('code') code: string | undefined,
    @Query('state') state: string | undefined,
    @Query('error') error: string | undefined,
    @Res() res: Response,
  ) {
    const frontendOrigin = this.config.get('FRONTEND_ORIGIN') ?? 'http://localhost:4200';
    const settingsUrl = `${frontendOrigin}/app/settings`;

    if (error || !code || !state) {
      return res.redirect(`${settingsUrl}?mp=error`);
    }

    try {
      const { storeId, tokens } = await this.oauth.exchangeCode(state, code);
      await this.prisma.store.update({
        where: { id: storeId },
        data: {
          mpUserId: tokens.userId,
          mpPublicKey: tokens.publicKey,
          mpAccessToken: tokens.accessToken,
          mpRefreshToken: tokens.refreshToken,
          mpTokenExpiresAt: tokens.expiresAt,
          mpConnectedAt: new Date(),
        },
      });
      return res.redirect(`${settingsUrl}?mp=connected`);
    } catch {
      return res.redirect(`${settingsUrl}?mp=error`);
    }
  }

  @Get('webhooks')
  health() {
    if (!this.oauth.isConfigured()) {
      throw new DomainError('Mercado Pago não configurado.', 'MP_NOT_CONFIGURED', 503);
    }
    return { ok: true };
  }

  @Post('webhooks')
  async webhook(
    @Body() body: Record<string, unknown>,
    @Query('topic') topic?: string,
    @Query('id') legacyId?: string,
  ) {
    const payload = {
      type: (body['type'] as string | undefined) ?? topic,
      action: body['action'] as string | undefined,
      data: {
        id:
          (body['data'] as { id?: string | number } | undefined)?.id ?? legacyId,
      },
      user_id: body['user_id'] as string | number | undefined,
    };
    return this.webhooks.handleNotification(payload);
  }
}
