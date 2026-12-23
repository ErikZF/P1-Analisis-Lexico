# P1-Analisis-Lexico

Analizador léxico implementado en Java utilizando **JFlex 1.9.1** y **Java CUP 11b** 

## Requisitos
- **Java JDK 11+** (`java` y `javac` en el `PATH`).
- Librerías en la carpeta `lib/`:
  - `jflex-full-1.9.1.jar`
  - `java-cup-11b.jar`
  - `java-cup-11b-runtime.jar`

## Estructura del proyecto
```text
.
├── lib/           # JARs de JFlex y Java CUP
├── src/           # Código fuente (parser.cup, lexer.flex, Main.java)
├── generated/     # Archivos generados (sym.java, parser.java, Lexer.java)
├── out/           # Archivos compilados (.class)
├── pruebas/       # Archivos fuente de prueba (UTF-8)
└── salida/        # Resultados generados (tokens.txt y errores.txt)
```

## Cómo compilar y ejecutar (Windows PowerShell)

Ejecuta los siguientes comandos desde la **raíz del proyecto**:

### 1. Generar `sym.java` y `parser.java` con CUP
```powershell
java -jar lib\java-cup-11b.jar -destdir generated src\parser.cup
```

### 2. Generar `Lexer.java` con JFlex
```powershell
java -jar lib\jflex-full-1.9.1.jar --nobak --encoding UTF-8 -d generated src\lexer.flex
```

### 3. Compilar el proyecto
```powershell
javac -encoding UTF-8 -cp "lib\java-cup-11b-runtime.jar" -d out generated\*.java src\Main.java
```

### 4. Ejecutar el analizador léxico
Pasa la ruta del archivo fuente (en UTF-8) como argumento:
```powershell
java -cp "out;lib\java-cup-11b-runtime.jar" Main pruebas\01_estructurada_basica.txt
```


## Salidas generadas
Al finalizar la ejecución, el programa imprime los resultados en consola y genera dos archivos en la carpeta `salida/`:
- `salida/tokens.txt`: Tabla alineada con `TIPO`, `LEXEMA`, `LINEA` y `COLUMNA`.
- `salida/errores.txt`: Lista de errores léxicos detectados (caracteres inválidos, cadenas o comentarios sin cerrar). Si no hubo errores, el archivo queda vacío.

## Pruebas incluidas
- `pruebas/01_estructurada_basica.txt`: Programa corto con variables, tipos, literales, función `gift`, `coal navidad` y comentarios.
- `pruebas/02_estructurada_control.txt`: Estructuras de control (`if/elif/else`, `loop`, `switch/case/default`), arreglos y operadores relacionales/lógicos.
- `pruebas/03_no_estructurada_tokens.txt`: Secuencia no estructurada de tokens válidos (el scanner los reconoce sin importar el orden sintáctico).
- `pruebas/04_errores_panico.txt`: Casos de error léxico y recuperación en Modo Pánico.
