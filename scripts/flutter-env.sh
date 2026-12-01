# Girls Health — ambiente Flutter (source antes de comandos)
# Uso: source scripts/flutter-env.sh
export ANDROID_HOME="$HOME/Android/Sdk"
export JAVA_HOME="$(ls -d "$HOME"/.local/jdk/jdk-* 2>/dev/null | head -1)"
export PATH="$HOME/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
# Testes drift no host precisam de libsqlite3.so (symlink -> libsqlite3.so.0)
export LD_LIBRARY_PATH="$HOME/.local/lib:${LD_LIBRARY_PATH:-}"
