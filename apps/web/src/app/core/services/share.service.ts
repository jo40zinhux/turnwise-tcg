import { Injectable, inject } from '@angular/core';
import { PublicEventView } from '../models/domain';
import { ToastService } from './toast.service';
import { formatBrl, formatEventWhen } from '../../shared/pipes/formatters';

@Injectable({ providedIn: 'root' })
export class ShareService {
  private readonly toast = inject(ToastService);

  buildEventShareText(view: PublicEventView, url: string): string {
    const time = formatEventWhen(view.event.startsAt);
    const price = formatBrl(view.event.priceCents);
    const rules = view.event.rules.trim() || 'Consulte a página do evento.';

    return `🔥 **${view.event.name}** 🔥

Está chegando mais um evento de **${view.game.name}**! 🃏

🕐 **Horário:** ${time}
📜 **Regras:** ${rules}
💰 **Valor:** ${price}

🎟️ **Inscreva-se aqui:**

${url}

Bora jogar? 👊
**Garanta sua vaga!**`;
  }

  async shareEvent(view: PublicEventView, url: string): Promise<void> {
    const text = this.buildEventShareText(view, url);

    if (typeof navigator !== 'undefined' && navigator.share) {
      try {
        await navigator.share({
          title: view.event.name,
          text,
        });
        return;
      } catch (error) {
        if (error instanceof DOMException && error.name === 'AbortError') {
          return;
        }
      }
    }

    await navigator.clipboard.writeText(text);
    this.toast.show('Texto copiado. Cole no WhatsApp ou onde preferir.');
  }
}
