import 'package:flutter/widgets.dart';
import 'package:turnwise_tcg/core/l10n/l10n.dart';

/// Textos pt-BR do app para testes que não montam widgets.
final AppLocalizations testL10n = lookupAppLocalizations(const Locale('pt'));

/// Delegates e locale para `MaterialApp` em testes de widget.
const testLocalizationsDelegates = AppLocalizations.localizationsDelegates;
const testSupportedLocales = AppLocalizations.supportedLocales;
const testLocale = Locale('pt', 'BR');
