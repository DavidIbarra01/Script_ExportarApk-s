#!/bin/bash

# --- CONFIGURACIÓN ---
# Modifica estas variables según tus necesidades

# 1. Nombre de la carpeta del proyecto de Android Studio que quieres procesar
NOMBRE_PROYECTO="Z_U2_IBARRA_CASTANEDA_DAVID_ALEJANDRO"

# 2. Elige el formato del nombre para el archivo final (descomenta solo una opción)

# Opción A: Nombre simple basado en el proyecto (ideal para compartir)
#NOMBRE_ARCHIVO_FINAL=$NOMBRE_PROYECTO

# Opción B: Formato para entrega de estudiante (modifica con tus datos)
APELLIDO_PATERNO="IBARRA"
APELLIDO_MATERNO="CASTANEDA"
NOMBRES="DAVID_ALEJANDRO"
CLAVE_GRUPO="itiid-76136"
NOMBRE_ARCHIVO_FINAL="${CLAVE_GRUPO}_${APELLIDO_PATERNO}_${APELLIDO_MATERNO}_${NOMBRES}"


# --- LÓGICA DEL SCRIPT ---
# No necesitas modificar nada a partir de aquí

# Validar que la carpeta del proyecto exista
if [ ! -d "$NOMBRE_PROYECTO" ]; then
    echo "Error: El directorio del proyecto '$NOMBRE_PROYECTO' no fue encontrado."
    echo "Asegúrate de que el script está en la misma carpeta que el proyecto."
    exit 1
fi

# Directorio temporal para trabajar de forma segura
DIR_TEMPORAL="extraccion_temporal"
rm -rf "$DIR_TEMPORAL" # Limpiar cualquier ejecución anterior
mkdir -p "$DIR_TEMPORAL"

echo "Iniciando la extracción de archivos de '$NOMBRE_PROYECTO'..."

# 1. Copiar archivos fuente y recursos importantes
echo "Copiando archivos fuente, recursos y librerías (.java, .kt, .xml, .jar, etc.)..."
# Creamos una estructura de directorios similar dentro de la carpeta temporal
(
    cd "$NOMBRE_PROYECTO" || exit
    find . -type f \( \
        -name "*.java" -o -name "*.kt" -o -name "*.kts" -o \
        -name "*.xml" -o -name "*.png" -o -name "*.jpg" -o \
        -name "*.jpeg" -o -name "*.jar" -o -name "*.gradle" -o \
        -name "gradle-wrapper.properties" -o -name "settings.gradle" -o \
        -name "proguard-rules.pro" -o -name ".gitignore" \
    \) -not -path "*/build/*" \
       -not -path "*/.gradle/*" \
       -not -path "*/.idea/*" \
       -exec rsync -R {} "../$DIR_TEMPORAL" \;
)

# 2. Copiar el archivo APK
echo "Buscando y copiando el archivo APK de depuración..."
APK_PATH=$(find "$NOMBRE_PROYECTO/app/build/outputs/apk/debug" -name "app-debug.apk" -type f | head -n 1)

if [ -f "$APK_PATH" ]; then
    cp "$APK_PATH" "${NOMBRE_ARCHIVO_FINAL}.apk"
    echo "APK copiado como '${NOMBRE_ARCHIVO_FINAL}.apk'"
else
    echo "Advertencia: No se encontró el archivo 'app-debug.apk'. Asegúrate de que el proyecto haya sido compilado."
fi

# 3. Comprimir todos los archivos extraídos en un solo .zip
echo "Comprimiendo los archivos en '${NOMBRE_ARCHIVO_FINAL}.zip'..."
(
    cd "$DIR_TEMPORAL" || exit
    zip -r "../${NOMBRE_ARCHIVO_FINAL}.zip" .
)

# 4. Limpieza
echo "Limpiando archivos temporales..."
rm -rf "$DIR_TEMPORAL"

echo "¡Proceso completado!"
echo "Archivos generados:"
echo "1. APK de la aplicación: ${NOMBRE_ARCHIVO_FINAL}.apk"
echo "2. ZIP con fuentes: ${NOMBRE_ARCHIVO_FINAL}.zip"
