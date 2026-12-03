import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding_logic.dart';

/// Nome/alcunha guardado no onboarding (vazio se ainda não existir).
final displayNameProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(ProfileKeys.displayName) ?? '';
});
