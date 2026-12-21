import java_cup.runtime.Symbol;
import java.io.BufferedReader;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;

// Objetivos: Leer un archivo fuente y ejecutar el analizador lexico.
// Entradas: Ruta del archivo fuente desde la linea de comandos.
// Salidas: Tokens y errores lexicos encontrados, mostrados en consola.
// Restricciones: El archivo de entrada debe estar codificado en UTF-8.
public class Main {
    public static void main(String[] args) {
        // Verificar que se indique la ruta del archivo fuente.
        if (args.length != 1) {
            System.err.println("Uso: java Main <archivo_fuente>");
            System.exit(1);
        }

        try (BufferedReader reader = Files.newBufferedReader(Path.of(args[0]), StandardCharsets.UTF_8)) {
            Lexer lexer = new Lexer(reader);
            Symbol token;

            // Recorrer los tokens hasta el fin del archivo.
            System.out.println("Tipo\tLexema\tLinea\tColumna");
            while ((token = lexer.next_token()).sym != sym.EOF) {
                System.out.printf("%s\t%s\t%d\t%d%n",
                        sym.terminalNames[token.sym], token.value, token.left, token.right);
            }

            // Mostrar los errores registrados durante el analisis lexico.
            for (String error : lexer.errores) {
                System.err.println(error);
            }
        } catch (IOException | InvalidPathException e) {
            System.err.println("Error al leer el archivo: " + e.getMessage());
            System.exit(1);
        }
    }
}
