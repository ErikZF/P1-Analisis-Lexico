import java_cup.runtime.Symbol;

// Para generar el Lexer desde la raiz del proyecto:
// java -jar lib/jflex-full-1.9.1.jar --encoding UTF-8 -d generated src/lexer.flex
// Desde Main se crea un Lexer con un Reader y se llama a next_token() hasta sym.EOF.
// Cada Symbol contiene el tipo (sym), el lexema (value), la linea (left) y la columna (right).

%%

%public
%class Lexer
%cup
%unicode
%line
%column

%{
    // Las posiciones empiezan en 1 para el archivo de salida.
    private Symbol crearToken(int tipo) {
        return new Symbol(tipo, yyline + 1, yycolumn + 1, yytext());
    }
%}

Espacios = [ \t\r\n]+

%%

// Ejemplo de una regla; aqui se agregaran los demas tokens.
"»"             { return crearToken(sym.FIN_EXPRESION); }

// Ignorar espacios y saltos de linea.
{Espacios}       { /* Omitir. */ }

// Fin del archivo.
<<EOF>>          { return crearToken(sym.EOF); }

// Pendiente: implementar el manejo de errores y el modo panico.
[^]              { throw new IllegalArgumentException("Caracter no reconocido: " + yytext()); }
