import java_cup.runtime.Symbol;
import java.util.ArrayList;
import java.util.List;
// Objectivos:
// Para generar el Lexer desde la raiz del proyecto:
// java -jar lib/jflex-full-1.9.1.jar --encoding UTF-8 -d generated src/lexer.flex
// Desde Main se crea un Lexer con un Reader y se llama a next_token() hasta sym.EOF.
// Cada Symbol contiene el tipo (sym), el lexema (value), la linea (left) y la columna (right).
// Entradas: flujo de caracteres. 
// Salidas: Objectos Symbol (tipo, linea, columna, lexema).
// Restricciones: Solo reconoce los tokens del Anexo 1.

%%

%public
%class Lexer
%cup
%unicode 
%line
%column

%{  
    // Es un metodo para crear un Symbol (o token)
    // Las posiciones empiezan en 1 para el archivo de salida.
    private Symbol crearToken(int tipo) {
        return new Symbol(tipo, yyline + 1, yycolumn + 1, yytext());
    }

    // Lista de errores lexicos para Main.java
    public List<String> errores = new ArrayList<>();

    // Buffer y posicion inicial para cadenas y comentarios multilineas
    private StringBuilder bufferString = new StringBuilder();
    private int inicioLinea;
    private int inicioColumna;

    // Registrar un error lexico en una posicion especifica
    private void registrarError(int linea, int columna, String detalle) {
        errores.add("ERROR LEXICO - Linea: " + linea + ", Columna: " + columna + " " + detalle);
    }
%}


FIN_LINEA = \r|\n|\r\n
ESPACIOS = {FIN_LINEA} | [ \t\f]

// Patron para comentario de una linea (inicia con |)
COMENTARIO_LINEA = "|" [^\r\n]*

// Patrones para enteros Y flotantes:
ENTERO = 0 | [1-9][0-9]*
FLOTANTE = 0\.0 | (0 | [1-9][0-9]*) \. ([0-9]* [1-9] | 0 )  

// Identificador:
IDENTIFICADOR = [a-zA-Z_][a-zA-Z0-9_]*

// Patron para Literal Char (tiene que ir entre '' )
CHAR = \' ( [^\'\\\r\n] | \\[ntr\'\"\\] ) \'

// Definir ESTADOS
%state STRING
%state COMENTARIO
%state PANICO


%%
// Seccion de Reglas lexicas

// Parabras reservadas 
<YYINITIAL> "glob"          { return crearToken(sym.GLOB); }
<YYINITIAL> "loc"           { return crearToken(sym.LOC); }
<YYINITIAL> "gift"          { return crearToken(sym.GIFT); }
<YYINITIAL> "coal"          { return crearToken(sym.COAL); }
<YYINITIAL> "navidad"       { return crearToken(sym.NAVIDAD); }

<YYINITIAL> "if"           { return crearToken(sym.IF); }
<YYINITIAL> "elif"         { return crearToken(sym.ELIF); }
<YYINITIAL> "else"         { return crearToken(sym.ELSE); }
<YYINITIAL> "loop"         { return crearToken(sym.LOOP); }
<YYINITIAL> "exit"         { return crearToken(sym.EXIT); }
<YYINITIAL> "when"         { return crearToken(sym.WHEN); }
<YYINITIAL> "end"          { return crearToken(sym.END); }
<YYINITIAL> "switch"       { return crearToken(sym.SWITCH); }
<YYINITIAL> "case"         { return crearToken(sym.CASE); }
<YYINITIAL> "default"      { return crearToken(sym.DEFAULT); }
<YYINITIAL> ":"            { return crearToken(sym.DOS_PUNTOS); }
<YYINITIAL> "break"        { return crearToken(sym.BREAK); }
<YYINITIAL> "return"       { return crearToken(sym.RETURN); }

<YYINITIAL>"get"           { return crearToken(sym.GET); }
<YYINITIAL> "show"         { return crearToken(sym.SHOW); }

<YYINITIAL>"pot"           { return crearToken(sym.POTENCIA); }
<YYINITIAL>"mod"           { return crearToken(sym.MODULO); }

// Tipos de datos 
<YYINITIAL> "int"              { return crearToken(sym.TIPO_ENTERO); }
<YYINITIAL> "float"            { return crearToken(sym.TIPO_FLOTANTE); }
<YYINITIAL> "bool"             { return crearToken(sym.TIPO_BOOLEANO); }
<YYINITIAL> "char"             { return crearToken(sym.TIPO_CARACTER); }
<YYINITIAL> "string"           { return crearToken(sym.TIPO_CADENA); }

// Literales 
<YYINITIAL> "true" | "false"   { return crearToken(sym.LITERAL_BOOLEANO); }
<YYINITIAL> {FLOTANTE}         { return crearToken(sym.LITERAL_FLOTANTE); }
<YYINITIAL> {ENTERO}           { return crearToken(sym.LITERAL_ENTERO); }
<YYINITIAL> {CHAR}             { return crearToken(sym.LITERAL_CARACTER); }

// Identificadores 
// después de reservadas, tipos y bool porque 
// si llega por ejemplo un lexema reservada este forma un token de tipo ID
<YYINITIAL>    {IDENTIFICADOR}    { return crearToken(sym.IDENTIFICADOR); }

// Operadores aritmeticos
// Los operadores de dos caracteres se reconocen como un solo token.
<YYINITIAL> "++"            { return crearToken(sym.INCREMENTO); }
<YYINITIAL> "--"            { return crearToken(sym.DECREMENTO); }
<YYINITIAL> "//"            { return crearToken(sym.DIVISION_ENTERA); }
<YYINITIAL> "+"             { return crearToken(sym.SUMA); }
<YYINITIAL> "-"             { return crearToken(sym.RESTA); }
<YYINITIAL> "*"             { return crearToken(sym.MULTIPLICACION); }
<YYINITIAL> "/"             { return crearToken(sym.DIVISION); }

// Operadores relacionales
<YYINITIAL> "<="            { return crearToken(sym.MENOR_IGUAL); }
<YYINITIAL> ">="            { return crearToken(sym.MAYOR_IGUAL); }
<YYINITIAL> "=="            { return crearToken(sym.IGUAL); }
<YYINITIAL> "!="            { return crearToken(sym.DIFERENTE); }
<YYINITIAL> "<"             { return crearToken(sym.MENOR); }
<YYINITIAL> ">"             { return crearToken(sym.MAYOR); }

// Operadores logicos
<YYINITIAL> "λ"             { return crearToken(sym.CONJUNCION); }
<YYINITIAL> "θ"             { return crearToken(sym.DISYUNCION); }
<YYINITIAL> "Σ"             { return crearToken(sym.NEGACION); }

// Asignacion
<YYINITIAL> "Ͱ"             { return crearToken(sym.ASIGNACION); }

// Agrupadores y delimitadores
<YYINITIAL> "є"             { return crearToken(sym.PARENTESIS_ABRE); }
<YYINITIAL> "э"             { return crearToken(sym.PARENTESIS_CIERRA); }
<YYINITIAL> "¿"             { return crearToken(sym.BLOQUE_ABRE); }
<YYINITIAL> "?"             { return crearToken(sym.BLOQUE_CIERRA); }
<YYINITIAL> "ʃ"             { return crearToken(sym.CORCHETE_ABRE); }
<YYINITIAL> "ʅ"             { return crearToken(sym.CORCHETE_CIERRA); }
<YYINITIAL> "»"             { return crearToken(sym.FIN_EXPRESION); }
<YYINITIAL> ","             { return crearToken(sym.COMA); }

// Ignorar comentarios de una linea hasta el salto de linea o fin del archivo.
<YYINITIAL> {COMENTARIO_LINEA} { /* Omitir. */ }

// Ignorar espacios y saltos de linea.
<YYINITIAL> {ESPACIOS}       { /* Omitir. */ }

// logica para estados STRING, COMENTARIO Y PANICO
// cuando lee un <"> entra a estado STRING 
<YYINITIAL> "\"" {
    bufferString.setLength(0);
    inicioLinea = yyline + 1;
    inicioColumna = yycolumn + 1;
    yybegin(STRING);
}  

// cuando lee un <¡> entra a estado comentario
<YYINITIAL> "¡" {
    inicioLinea = yyline + 1;
    inicioColumna = yycolumn + 1;
    yybegin(COMENTARIO);
}  

// fin del archivo en estado normal
<YYINITIAL> <<EOF>>          { return crearToken(sym.EOF); }

// error lexico en estado normal, se activa el modo panico para seguir analizando
<YYINITIAL> [^] { 
    registrarError(yyline + 1, yycolumn + 1, "Caracter no reconocido: " + yytext() + "." ); 
    yybegin(PANICO);
}



// Estado string
<STRING> {
    "\"" {
        yybegin(YYINITIAL);
        return new Symbol(sym.LITERAL_CADENA, inicioLinea, inicioColumna, "\"" + bufferString.toString() + "\"");
    }
    \\[^\r\n] {
        bufferString.append(yytext());
    }
    [^\r\n\"\\]+ {
        bufferString.append(yytext());
    }
    {FIN_LINEA} {
        registrarError(inicioLinea, inicioColumna, "Cadena de texto sin cerrar antes del fin de linea.");
        yybegin(YYINITIAL);
    }
    <<EOF>> {
        registrarError(inicioLinea, inicioColumna, "Cadena de texto sin cerrar al final del archivo.");
        yybegin(YYINITIAL);
        return crearToken(sym.EOF);
    }
}

// Estado comentario multilineas (¡ ... !) 
<COMENTARIO> {
    "!" {
        yybegin(YYINITIAL);
    }
    [^!]+ {
        /* Se ignora */
    }
    <<EOF>> {
        registrarError(inicioLinea, inicioColumna, "Comentario multilinea sin cerrar al final del archivo.");
        yybegin(YYINITIAL);
        return crearToken(sym.EOF);
    }
}

// Estado panico (descarta el resto de la linea)
<PANICO> {
    [^\r\n]+ {
        /* Descartar el resto de la linea con error */
    }
    {FIN_LINEA} {
        yybegin(YYINITIAL);
    }
    <<EOF>> {
        yybegin(YYINITIAL);
        return crearToken(sym.EOF);
    }
}



