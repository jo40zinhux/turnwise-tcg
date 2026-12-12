/// Bundled match feedback sounds and guidance for replacing placeholders.
///
/// Each [MatchSound] documents the **style to search for** when sourcing real
/// assets (Freesound, Pixabay, etc.). Keep files short (<200 ms), quiet, and
/// neutral — TurnWise is a table companion, not an arcade game.
enum MatchSound {
  /// **Estilo:** tick de confirmação UI curto (~50–80 ms), seco e neutro.
  /// Buscar: "ui click soft", "subtle tap", "keyboard confirm" — sem reverb.
  /// Usado em: ação válida registada (success/info snackbar).
  actionTick('sounds/action_tick.mp3'),

  /// **Estilo:** toque suave mais baixo que o tick (~60 ms), quase inaudível.
  /// Buscar: "soft deny", "muted tap", "ui unavailable" — tom empático, não agressivo.
  /// Usado em: ação esgotada ou indisponível (chip bloqueado).
  actionUnavailable('sounds/action_unavailable.mp3'),

  /// **Estilo:** erro empático (~100–150 ms), tom grave mas curto.
  /// Buscar: "error soft", "gentle buzz", "invalid action" — evitar alarmes/harsh beep.
  /// Usado em: erro de regra (snackbar error).
  actionError('sounds/action_error.mp3'),

  /// **Estilo:** transição leve (~80–120 ms), sensação de "passo seguinte".
  /// Buscar: "whoosh tiny", "phase transition", "soft swipe" — distinto do tick de ação.
  /// Usado em: botão "Próxima fase".
  phaseAdvance('sounds/phase_advance.mp3'),

  /// **Estilo:** impacto médio (~120–180 ms), sensação de fecho/conclusão.
  /// Buscar: "turn complete", "soft thud", "checkpoint" — mais pesado que phase advance.
  /// Usado em: botão "Terminar turno".
  turnEnd('sounds/turn_end.mp3'),

  /// **Estilo:** celebração curta (~200–400 ms), chime/ding positivo.
  /// Buscar: "achievement ding", "success chime short", "trophy unlock" — único e memorável.
  /// Usado em: conquista desbloqueada (diálogo + resumo).
  achievementUnlock('sounds/achievement_unlock.mp3'),

  /// **Estilo:** aviso subtil (~100 ms), tom ascendente ou pulse suave.
  /// Buscar: "timer warning soft", "gentle alert", "countdown tick" — repetível sem irritar.
  /// Usado em: timer ≤5 min e ≤1 min (escalada visual).
  timerWarning('sounds/timer_warning.mp3'),

  /// **Estilo:** alerta firme mas curto (~150–250 ms), mais grave que warning.
  /// Buscar: "time up soft", "timer expired", "deadline" — não contínuo, não sirene.
  /// Usado em: timer expirou (0 s).
  timerExpired('sounds/timer_expired.mp3');

  const MatchSound(this.assetPath);

  /// Path relative to the Flutter `assets/` folder (for [AssetSource]).
  final String assetPath;
}
