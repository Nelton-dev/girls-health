# Girls Health — ambiente Flutter (source antes de comandos)
# Uso: source scripts/flutter-env.sh
export ANDROID_HOME="$HOME/Android/Sdk"
export JAVA_HOME="$(ls -d "$HOME"/.local/jdk/jdk-* 2>/dev/null | head -1)"
export PATH="$HOME/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
