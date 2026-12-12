import { Component, inject, signal } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { Store } from '../../core/models/domain';
import { StoreService } from '../../core/services/app-services';
import { ToastService } from '../../core/services/toast.service';

@Component({
  selector: 'tw-store-settings-page',
  template: `
    <main class="page-narrow stack-lg">
      <h1>Loja</h1>
      @if (store(); as item) {
        <section class="surface stack">
          <h3>{{ item.name }}</h3>
          <p class="muted">{{ item.locationName }}</p>
          <p class="muted">{{ item.address }}</p>
          <p class="muted">{{ item.city }}/{{ item.state }}</p>
          <p>WhatsApp: {{ item.whatsapp }}</p>
          <p class="muted">
            Reembolso padrão:
            @if (item.defaultRefundPolicy.enabled) {
              taxa de {{ item.defaultRefundPolicy.feePercent }}%
            } @else {
              não garante reembolso automático
            }
          </p>
          <p class="subtle">Cadastro de novas lojas é feito por convite neste MVP.</p>
        </section>

        <section class="surface stack">
          <h3>Mercado Pago</h3>
          <p class="muted">
            Cada loja conecta a própria conta. Os pagamentos online dos eventos vão direto para você.
          </p>
          @if (item.mercadoPago?.connected) {
            <p class="banner-info">
              Conta conectada
              @if (item.mercadoPago?.mpUserId) {
                · vendedor {{ item.mercadoPago?.mpUserId }}
              }
            </p>
            <button class="btn btn-ghost" type="button" [disabled]="busy()" (click)="disconnect()">
              Desconectar
            </button>
          } @else if (item.mercadoPago?.configured) {
            <button class="btn btn-primary" type="button" [disabled]="busy()" (click)="connect()">
              Conectar conta Mercado Pago
            </button>
          } @else {
            <p class="banner-warning">
              Mercado Pago ainda não configurado no servidor (MP_CLIENT_ID / MP_CLIENT_SECRET).
            </p>
          }
        </section>
      }
    </main>
  `,
})
export class StoreSettingsPageComponent {
  private readonly stores = inject(StoreService);
  private readonly toast = inject(ToastService);
  private readonly route = inject(ActivatedRoute);
  readonly store = signal<Store | null>(null);
  readonly busy = signal(false);

  constructor() {
    void this.reload();
    const mp = this.route.snapshot.queryParamMap.get('mp');
    if (mp === 'connected') {
      this.toast.show('Mercado Pago conectado.');
    } else if (mp === 'error') {
      this.toast.show('Não foi possível conectar o Mercado Pago.');
    }
  }

  async connect() {
    this.busy.set(true);
    try {
      const { authUrl } = await this.stores.mercadoPagoConnectUrl();
      window.location.href = authUrl;
    } catch {
      this.toast.show('Conexão Mercado Pago indisponível.');
    } finally {
      this.busy.set(false);
    }
  }

  async disconnect() {
    this.busy.set(true);
    try {
      await this.stores.disconnectMercadoPago();
      this.toast.show('Mercado Pago desconectado.');
      await this.reload();
    } finally {
      this.busy.set(false);
    }
  }

  private async reload() {
    this.store.set(await this.stores.current());
  }
}
