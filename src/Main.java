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
// Salidas: Archivo salida/tokens.txt con los tokens y errores lexicos en consola.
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
            Path archivoSalida = Path.of("salida", "tokens.txt");

            // Evitar sobrescribir el archivo fuente si coincide con el de salida.
            if (Files.exists(archivoSalida) && Files.isSameFile(archivoEntrada, archivoSalida)) {
                throw new IOException("El archivo fuente debe ser distinto al archivo de salida.");
            }

            // Crear la carpeta de salida si no existe.
            Files.createDirectories(archivoSalida.getParent());

            try (BufferedReader reader = Files.newBufferedReader(archivoEntrada, StandardCharsets.UTF_8);
                 BufferedWriter writer = Files.newBufferedWriter(archivoSalida, StandardCharsets.UTF_8)) {
                Lexer lexer = new Lexer(reader);
                Symbol token;

                // Escribir el encabezado en consola y en el archivo.
                String encabezado = "Tipo\tLexema\tLinea\tColumna";
                System.out.println(encabezado);
                writer.write(encabezado);
                writer.newLine();

                // Recorrer los tokens hasta EOF y guardar la informacion de cada uno.
                while ((token = lexer.next_token()).sym != sym.EOF) {
                    String linea = String.format("%s\t%s\t%d\t%d",
                            sym.terminalNames[token.sym], token.value, token.left, token.right);
                    System.out.println(linea);
                    writer.write(linea);
                    writer.newLine();
                }

                // Mostrar los errores registrados durante el analisis lexico.
                for (String error : lexer.errores) {
                    System.err.println(error);
                }
            }

            System.out.println("Archivo de salida generado: " + archivoSalida);
        } catch (IOException | InvalidPathException e) {
            System.err.println("Error al leer o escribir el archivo: " + e.getMessage());
            System.exit(1);
        }
    }
}
