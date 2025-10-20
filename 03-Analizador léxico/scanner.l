%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int line_num = 1;
%}

%option noyywrap

DIGIT       [0-9]
OCTAL_DIGIT [0-7]
HEX_DIGIT   [0-9a-fA-F]
HEX_PREFIX  [xX]
ID_START    [a-zA-Z_]
ID_CONT     [a-zA-Z0-9_]

%%

\n                              { line_num++; }
"//"[^\n]*                      { /* comentario de línea */ }
"/*"([^*]|\*+[^*/])*\*+\/       { /* comentario multilínea */ }


\"(\\.|[^\"\\])*\"              { printf("LITERAL_CADENA en linea %d: %s\n", line_num, yytext); }
\'(\\.|[^'\\])\'                { printf("CONSTANTE_CARACTER en linea %d: %s\n", line_num, yytext); }


"int"|"char"|"float"|"double"|"void"|"short"|"long"|"signed"|"unsigned"|"struct"|"union"|"enum" { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }

"if"|"else"|"while"|"for"|"do"|"switch"|"case"|"default"|"break"|"continue"|"goto"              { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }

"const"|"volatile"                                                                              { printf("PALABRA_RESERVADA_CALIFICADOR en linea %d: %s\n", line_num, yytext); }

"static"|"extern"|"auto"|"register"                                                             { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }

"typedef"|"sizeof"|"return"                                                                     { printf("PALABRA_RESERVADA_OTRO en linea %d: %s\n", line_num, yytext); }

"#include"|"#define"|"#ifdef"|"#ifndef"|"#endif"                                                { printf("PALABRA_RESERVADA_PREPROCESADOR en linea %d: %s\n", line_num, yytext); }


{ID_START}{ID_CONT}*             { printf("IDENTIFICADOR en linea %d: %s\n", line_num, yytext); }

"<<"        { printf("OP_SHIFT_IZQ en linea %d: %s\n", line_num, yytext); }
">>"        { printf("OP_SHIFT_DER en linea %d: %s\n", line_num, yytext); }
"<<="       { printf("OP_ASIG_SHIFT_IZQ en linea %d: %s\n", line_num, yytext); }
">>="       { printf("OP_ASIG_SHIFT_DER en linea %d: %s\n", line_num, yytext); }
"++"        { printf("OP_INCREMENTO en linea %d: %s\n", line_num, yytext); }
"--"        { printf("OP_DECREMENTO en linea %d: %s\n", line_num, yytext); }
"+="        { printf("OP_ASIG_SUMA en linea %d: %s\n", line_num, yytext); }
"-="        { printf("OP_ASIG_RESTA en linea %d: %s\n", line_num, yytext); }
"*="        { printf("OP_ASIG_MULT en linea %d: %s\n", line_num, yytext); }
"/="        { printf("OP_ASIG_DIV en linea %d: %s\n", line_num, yytext); }
"%="        { printf("OP_ASIG_MOD en linea %d: %s\n", line_num, yytext); }
"&="        { printf("OP_ASIG_AND en linea %d: %s\n", line_num, yytext); }
"^="        { printf("OP_ASIG_XOR en linea %d: %s\n", line_num, yytext); }
"|="        { printf("OP_ASIG_OR en linea %d: %s\n", line_num, yytext); }
"<="        { printf("OP_MENOR_IGUAL en linea %d: %s\n", line_num, yytext); }
">="        { printf("OP_MAYOR_IGUAL en linea %d: %s\n", line_num, yytext); }
"=="        { printf("OP_IGUAL en linea %d: %s\n", line_num, yytext); }
"!="        { printf("OP_DISTINTO en linea %d: %s\n", line_num, yytext); }
"&&"        { printf("OP_AND_LOGICO en linea %d: %s\n", line_num, yytext); }
"||"        { printf("OP_OR_LOGICO en linea %d: %s\n", line_num, yytext); }
"->"        { printf("OP_FLECHA en linea %d: %s\n", line_num, yytext); }
"+"         { printf("OP_SUMA en linea %d: %s\n", line_num, yytext); }
"-"         { printf("OP_RESTA en linea %d: %s\n", line_num, yytext); }
"*"         { printf("OP_MULT en linea %d: %s\n", line_num, yytext); }
"/"         { printf("OP_DIV en linea %d: %s\n", line_num, yytext); }
"%"         { printf("OP_MOD en linea %d: %s\n", line_num, yytext); }
"="         { printf("OP_ASIGNACION en linea %d: %s\n", line_num, yytext); }
"<"         { printf("OP_MENOR en linea %d: %s\n", line_num, yytext); }
">"         { printf("OP_MAYOR en linea %d: %s\n", line_num, yytext); }
"!"         { printf("OP_NOT en linea %d: %s\n", line_num, yytext); }
"&"         { printf("OP_AND en linea %d: %s\n", line_num, yytext); }
"|"         { printf("OP_OR en linea %d: %s\n", line_num, yytext); }
"^"         { printf("OP_XOR en linea %d: %s\n", line_num, yytext); }
"~"         { printf("OP_NOT_BIT en linea %d: %s\n", line_num, yytext); }
"?"         { printf("OP_TERNARIO_COND en linea %d: %s\n", line_num, yytext); }
":"         { printf("OP_TERNARIO_DOS_PUNTOS en linea %d: %s\n", line_num, yytext); }
"."         { printf("OP_PUNTO en linea %d: %s\n", line_num, yytext); }

";"         { printf("PUNTO_COMA en linea %d: %s\n", line_num, yytext); }
","         { printf("COMA en linea %d: %s\n", line_num, yytext); }
"("         { printf("PAREN_IZQ en linea %d: %s\n", line_num, yytext); }
")"         { printf("PAREN_DER en linea %d: %s\n", line_num, yytext); }
"{"         { printf("LLAVE_IZQ en linea %d: %s\n", line_num, yytext); }
"}"         { printf("LLAVE_DER en linea %d: %s\n", line_num, yytext); }
"["         { printf("CORCHETE_IZQ en linea %d: %s\n", line_num, yytext); }
"]"         { printf("CORCHETE_DER en linea %d: %s\n", line_num, yytext); }


[ \t\r]+                        { /* ignorar espacios en blanco */ }

0                                           { printf("CONSTANTE_ENTERA_DECIMAL en linea %d: %s\n", line_num, yytext); }
0{HEX_PREFIX}{HEX_DIGIT}+                   { printf("CONSTANTE_ENTERA_HEXA en linea %d: %s\n", line_num, yytext); }
0{OCTAL_DIGIT}+                             { printf("CONSTANTE_ENTERA_OCTAL en linea %d: %s\n", line_num, yytext); }
{DIGIT}+                                    { printf("CONSTANTE_ENTERA_DECIMAL en linea %d: %s\n", line_num, yytext); }
{DIGIT}+"."{DIGIT}+([eE][+-]?{DIGIT}+)?     { printf("CONSTANTE_REAL en linea %d: %s\n", line_num, yytext); }

.                                           { fprintf(stderr, "ERROR_LEXICO: Caracter no reconocido '%s' en linea %d\n", yytext, line_num); exit(1); }

%%


int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "Uso: %s <archivo_fuente.c>\n", argv[0]);
        return 1;
    }

    FILE *f = fopen(argv[1], "r");
    if (!f) {
        perror("No se pudo abrir el archivo");
        return 1;
    }
    yyin = f;
    yylex();
    printf("Analisis lexico finalizado: archivo valido.\n");
    fclose(f);
    return 0;
}