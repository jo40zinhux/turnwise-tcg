import { Component, effect, inject, input, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { PublicEventView, PublicParticipantsView } from '../../core/models/domain';
import { EventStatus, PaymentMode } from '../../core/models/enums';
import { EventService } from '../../core/services/app-services';
import { QrCodeService } from '../../core/services/qr-code.service';
import { ShareService } from '../../core/services/share.service';
import { CapacityMeterComponent } from '../../shared/ui/capacity-meter/capacity-meter.component';
import { SkeletonBlockComponent } from '../../shared/ui/skeleton-block/skeleton-block.component';
import { StatusChipComponent } from '../../shared/ui/status-chip/status-chip.component';
import { formatBrl, formatEventWhen, refundCopy } from '../../shared/pipes/formatters';

@Component({
  selector: 'tw-public-event-page',
  imports: [RouterLink, CapacityMeterComponent, StatusChipComponent, SkeletonBlockComponent],
  template: `
    <main class="page-narrow stack-lg">
      @if (loading()) {
        <tw-skeleton height="220px" />
      } @else if (error()) {
        <p class="field error">Evento não encontrado.</p>
      } @else {
        @if (view(); as data) {
        <p class="muted">{{ data.store.name }} · {{ data.store.city }}/{{ data.store.state }}</p>
        <h1>{{ data.event.name }}</h1>
        <div class="row">
          <span class="chip chip-neutral">{{ data.game.name }}</span>
          <tw-status-chip kind="event" [status]="data.event.status" />
        </div>
        <p>{{ formatWhen(data.event.startsAt) }}</p>
        <p class="muted">{{ data.event.locationName }}<br />{{ data.event.address }}</p>
        <p><strong>{{ formatPrice(data.event.priceCents) }}</strong> · {{ payLabel(data.event.paymentMode) }}</p>
        <tw-capacity-meter [capacity]="data.capacity" />
        @if (participants(); as list) {
          <section class="surface stack">
            <h3>Inscritos</h3>
            <p class="muted">
              {{ list.seatedCount }} inscrito{{ list.seatedCount === 1 ? '' : 's' }}
              @if (list.waitlistCount > 0) {
                · {{ list.waitlistCount }} na waitlist
              }
            </p>
            @if (list.visibleNames.length > 0) {
              <ul class="participant-names">
                @for (entry of list.visibleNames; track entry.displayName) {
                  <li>{{ entry.displayName }}</li>
                }
              </ul>
            }
            @if (list.hiddenCount > 0) {
              <p class="subtle">
                e mais {{ list.hiddenCount }} participante{{ list.hiddenCount === 1 ? '' : 's' }}
                (nome oculto)
              </p>
            }
          </section>
        }
        <p>{{ data.event.description }}</p>
        @if (data.event.rules) {
          <section class="surface">
            <h3>Instruções</h3>
            <p class="muted">{{ data.event.rules }}</p>
          </section>
        }
        <section class="banner-info">
          <strong>Reembolso</strong>
          <p>{{ refundText(data.event.refundPolicy.enabled, data.event.refundPolicy.feePercent) }}</p>
        </section>
        <div class="sticky-cta stack">
          @if (canRegister(data.event.status, data.event.allowWaitlist, data.capacity.available)) {
            <a class="btn btn-primary btn-block" [routerLink]="['/events', data.store.slug, data.event.publicId, 'register']">
              {{ data.capacity.available === 0 ? 'Entrar na waitlist' : 'Inscrever-se' }}
            </a>
          } @else {
            <button class="btn btn-primary btn-block" disabled>Inscrições encerradas</button>
          }
          <button class="btn btn-surface btn-block" type="button" (click)="share()">Compartilhar</button>
        </div>
        }
      }
    </main>
  `,
})
export class PublicEventPageComponent {
  private readonly events = inject(EventService);
  private readonly qr = inject(QrCodeService);
  private readonly shareService = inject(ShareService);
  readonly storeSlug = input.required<string>();
  readonly eventPublicId = input.required<string>();
  readonly view = signal<PublicEventView | null>(null);
  readonly participants = signal<PublicParticipantsView | null>(null);
  readonly loading = signal(true);
  readonly error = signal(false);
  readonly formatWhen = formatEventWhen;
  readonly formatPrice = formatBrl;
  readonly refundText = refundCopy;

  constructor() {
    effect(() => {
      const storeSlug = this.storeSlug();
      const eventPublicId = this.eventPublicId();
      void this.load(storeSlug, eventPublicId);
    });
  }

  payLabel(mode: string) {
    if (mode === PaymentMode.ONLINE) {
      return 'Pagamento online (Mercado Pago)';
    }
    if (mode === PaymentMode.PAY_ON_SITE) {
      return 'Pagamento no local';
    }
    return 'Online ou no local';
  }

  canRegister(status: string, waitlist: boolean, available: number) {
    if (status === EventStatus.OPEN) {
      return true;
    }
    return status === EventStatus.FULL && waitlist;
  }

  async share() {
    const data = this.view();
    if (!data) {
      return;
    }
    const url = this.qr.eventUrl(data.store.slug, data.event.publicId);
    await this.shareService.shareEvent(data, url);
  }

  private async load(storeSlug: string, eventPublicId: string) {
    this.loading.set(true);
    this.error.set(false);
    try {
      const [view, participants] = await Promise.all([
        this.events.getPublic(storeSlug, eventPublicId),
        this.events.getPublicParticipants(storeSlug, eventPublicId),
      ]);
      this.view.set(view);
      this.participants.set(participants);
    } catch {
      this.error.set(true);
    } finally {
      this.loading.set(false);
    }
  }
}
