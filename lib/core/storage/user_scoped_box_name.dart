import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Nome de caixa do Hive exclusivo de um usuário.
///
/// O Hive deixa nomes de caixa em minúsculas e o `uid` do Firebase diferencia
/// maiúsculas, então o `uid` entra como hash (hex, minúsculo) para dois
/// usuários nunca caírem na mesma caixa. Sem usuário, usa uma caixa à parte
/// que nunca é compartilhada com uma conta.
String userScopedBoxName(String base, String? userId) {
  if (userId == null || userId.isEmpty) return '${base}_signed_out';
  final digest = sha256.convert(utf8.encode(userId)).toString();
  return '${base}_${digest.substring(0, 32)}';
}
