import java_cup.runtime.Symbol;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;

// Objetivos: Leer un archivo fuente y ejecutar el analizador lexico.
// Entradas: Ruta del archivo fuente desde la linea de comandos.
// Salidas: Archivos salida/tokens.txt y salida/errores.txt, tambien mostrados en consola.
// Restricciones: El archivo de entrada debe estar codificado en UTF-8.
public class Main {
    public static void main(String[] args) {
        // Verificar que se indique la ruta del archivo fuente.
        if (args.length != 1) {
            System.err.println("Uso: java Main <archivo_fuente>");
            System.exit(1);
        }

        try {
            Path archivoEntrada = Path.of(args[0]);
            Path archivoTokens = Path.of("salida", "tokens.txt");
            Path archivoErrores = Path.of("salida", "errores.txt");

            // Evitar sobrescribir el archivo fuente si coincide con uno de salida.
            if ((Files.exists(archivoTokens) && Files.isSameFile(archivoEntrada, archivoTokens))
                    || (Files.exists(archivoErrores) && Files.isSameFile(archivoEntrada, archivoErrores))) {
                throw new IOException("El archivo fuente debe ser distinto a los archivos de salida.");
            }

            // Crear la carpeta de salida si no existe.
            Files.createDirectories(archivoTokens.getParent());

            try (BufferedReader reader = Files.newBufferedReader(archivoEntrada, StandardCharsets.UTF_8);
                 BufferedWriter writer = Files.newBufferedWriter(archivoTokens, StandardCharsets.UTF_8);
                 BufferedWriter writerErrores = Files.newBufferedWriter(archivoErrores, StandardCharsets.UTF_8)) {
                Lexer lexer = new Lexer(reader);
                Symbol token;

                // Escribir el encabezado alineado en consola y en el archivo.
                String encabezado = String.format("%-22s %-30s %-8s %-8s", "TIPO", "LEXEMA", "LINEA", "COLUMNA");
                String separador = "-".repeat(71);

                System.out.println(encabezado);
                System.out.println(separador);
                writer.write(encabezado);
                writer.newLine();
                writer.write(separador);
                writer.newLine();

                // Recorrer los tokens hasta EOF y guardar la informacion alineada de cada uno.
                while ((token = lexer.next_token()).sym != sym.EOF) {
                    String linea = String.format("%-22s %-30s %-8d %-8d",
                            sym.terminalNames[token.sym], token.value, token.left, token.right);
                    System.out.println(linea);
                    writer.write(linea);
                    writer.newLine();
                }

                // Mostrar y guardar los errores registrados durante el analisis lexico.
                for (String error : lexer.errores) {
                    System.err.println(error);
                    writerErrores.write(error);
                    writerErrores.newLine();
                }
            }

            System.out.println("Archivo de tokens generado: " + archivoTokens);
            System.out.println("Archivo de errores generado: " + archivoErrores);
        } catch (IOException | InvalidPathException e) {
            System.err.println("Error al leer o escribir el archivo: " + e.getMessage());
            System.exit(1);
        }
    }
}
