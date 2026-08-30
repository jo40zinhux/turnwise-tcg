import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createHash, randomBytes } from 'crypto';
import { DomainError } from '../common/domain-error';

export type MercadoPagoOAuthTokens = {
  userId: string;
  accessToken: string;
  refreshToken: string;
  publicKey: string;
  expiresAt: Date;
};

export type MercadoPagoConnectSession = {
  authUrl: string;
  state: string;
};

@Injectable()
export class MercadoPagoOAuthService {
  constructor(private readonly config: ConfigService) {}

  isConfigured(): boolean {
    return Boolean(
      this.config.get('MP_CLIENT_ID') &&
        this.config.get('MP_CLIENT_SECRET') &&
        this.config.get('MP_REDIRECT_URI'),
    );
  }

  createConnectSession(storeId: string): MercadoPagoConnectSession {
    this.requireConfigured();

    const state = this.signState(storeId);
    const codeVerifier = randomBytes(32).toString('base64url');
    const codeChallenge = createHash('sha256')
      .update(codeVerifier)
      .digest('base64url');

    const params = new URLSearchParams({
      response_type: 'code',
      client_id: this.config.getOrThrow('MP_CLIENT_ID'),
      redirect_uri: this.config.getOrThrow('MP_REDIRECT_URI'),
      platform_id: 'mp',
      state: `${state}.${codeVerifier}`,
      code_challenge: codeChallenge,
      code_challenge_method: 'S256',
    });

    return {
      authUrl: `https://auth.mercadopago.com/authorization?${params.toString()}`,
      state,
    };
  }

  async exchangeCode(rawState: string, code: string): Promise<{
    storeId: string;
    tokens: MercadoPagoOAuthTokens;
  }> {
    this.requireConfigured();

    const [statePart, ...verifierParts] = rawState.split('.');
    const codeVerifier = verifierParts.join('.');
    const storeId = this.verifyState(statePart);
    if (!codeVerifier) {
      throw new DomainError('Sessão OAuth inválida.', 'MP_OAUTH_FAILED');
    }

    const body: Record<string, string | boolean> = {
      client_id: this.config.getOrThrow('MP_CLIENT_ID'),
      client_secret: this.config.getOrThrow('MP_CLIENT_SECRET'),
      grant_type: 'authorization_code',
      code,
      redirect_uri: this.config.getOrThrow('MP_REDIRECT_URI'),
      code_verifier: codeVerifier,
    };
    if (this.config.get('MP_USE_SANDBOX') === 'true') {
      body.test_token = true;
    }

    const response = await fetch('https://api.mercadopago.com/oauth/token', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });

    if (!response.ok) {
      const detail = await response.text();
      throw new DomainError(
        `Não foi possível conectar a conta Mercado Pago. ${detail.slice(0, 200)}`,
        'MP_OAUTH_FAILED',
      );
    }

    const payload = (await response.json()) as {
      user_id: number;
      access_token: string;
      refresh_token: string;
      public_key: string;
      expires_in: number;
    };

    const expiresAt = new Date(Date.now() + payload.expires_in * 1000);

    return {
      storeId,
      tokens: {
        userId: String(payload.user_id),
        accessToken: payload.access_token,
        refreshToken: payload.refresh_token,
        publicKey: payload.public_key,
        expiresAt,
      },
    };
  }

  async refreshAccessToken(refreshToken: string): Promise<MercadoPagoOAuthTokens> {
    this.requireConfigured();

    const response = await fetch('https://api.mercadopago.com/oauth/token', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        client_id: this.config.getOrThrow('MP_CLIENT_ID'),
        client_secret: this.config.getOrThrow('MP_CLIENT_SECRET'),
        grant_type: 'refresh_token',
        refresh_token: refreshToken,
      }),
    });

    if (!response.ok) {
      throw new DomainError(
        'Token Mercado Pago expirado. Reconecte a conta da loja.',
        'MP_TOKEN_EXPIRED',
      );
    }

    const payload = (await response.json()) as {
      user_id: number;
      access_token: string;
      refresh_token: string;
      public_key: string;
      expires_in: number;
    };

    return {
      userId: String(payload.user_id),
      accessToken: payload.access_token,
      refreshToken: payload.refresh_token,
      publicKey: payload.public_key,
      expiresAt: new Date(Date.now() + payload.expires_in * 1000),
    };
  }

  private requireConfigured() {
    if (!this.isConfigured()) {
      throw new DomainError(
        'Mercado Pago não configurado no servidor.',
        'MP_NOT_CONFIGURED',
        503,
      );
    }
  }

  private signState(storeId: string): string {
    const secret = this.config.getOrThrow('JWT_SECRET');
    const nonce = randomBytes(8).toString('hex');
    const payload = `${storeId}:${nonce}`;
    const sig = createHash('sha256')
      .update(`${payload}:${secret}`)
      .digest('base64url');
    return Buffer.from(`${payload}:${sig}`).toString('base64url');
  }

  private verifyState(state: string): string {
    const secret = this.config.getOrThrow('JWT_SECRET');
    let decoded: string;
    try {
      decoded = Buffer.from(state, 'base64url').toString('utf8');
    } catch {
      throw new DomainError('Sessão OAuth inválida.', 'MP_OAUTH_FAILED');
    }

    const [storeId, nonce, sig] = decoded.split(':');
    if (!storeId || !nonce || !sig) {
      throw new DomainError('Sessão OAuth inválida.', 'MP_OAUTH_FAILED');
    }

    const expected = createHash('sha256')
      .update(`${storeId}:${nonce}:${secret}`)
      .digest('base64url');

    if (sig !== expected) {
      throw new DomainError('Sessão OAuth inválida.', 'MP_OAUTH_FAILED');
    }

    return storeId;
  }
}
