# Regras R8/ProGuard — Girls Health (Flutter Android)
#
# O Flutter já traz as regras essenciais; mantemos apenas os "keeps" dos
# plugins usados e evitamos avisos de classes opcionais.

# Flutter embedding e plugins registados por reflexão.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Drift/sqlite3 — acesso JNI/nativo.
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# Evidência para o Android verificar a assinatura do APK é feita pelo
# sistema; não é necessário manter nada específico da keystore.
