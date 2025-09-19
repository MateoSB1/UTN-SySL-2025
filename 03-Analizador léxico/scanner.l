%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int line_num = 1;
%}

%option noyywrap

/* Definiciones de patrones reutilizables */
DIGIT       [0-9]
NONZERO     [1-9]
HEX_DIGIT   [0-9a-fA-F]
ID_START    [a-zA-Z_]
ID_CONT     [a-zA-Z0-9_]

%%

/* -------------------------------
   Control de líneas y comentarios
   ------------------------------- */
\n                              { line_num++; }
"//"[^\n]*                      { /* comentario de línea */ }
"/*"([^*]|\*+[^*/])*\*+"/"      { /* comentario multilínea */ }

/* -------------------------------
   Constantes y literales
   ------------------------------- */
/* Literal cadena */
\"(\\.|[^\"\\])*\"              { printf("LITERAL_CADENA en linea %d: %s\n", line_num, yytext); }
/* Constante carácter */
\'(\\.|[^'\\])\'                { printf("CONSTANTE_CARACTER en linea %d: %s\n", line_num, yytext); }
/* Constante real */
{DIGIT}+"."{DIGIT}+([eE][+-]?{DIGIT}+)?   { printf("CONSTANTE_REAL en linea %d: %s\n", line_num, yytext); }
/* Constante hexadecimal */
0[xX]{HEX_DIGIT}+               { printf("CONSTANTE_ENTERA_HEXA en linea %d: %s\n", line_num, yytext); }
/* Constante octal */
0[0-7]+                         { printf("CONSTANTE_ENTERA_OCTAL en linea %d: %s\n", line_num, yytext); }
/* Constante decimal */
{DIGIT}+                        { printf("CONSTANTE_ENTERA_DECIMAL en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Palabras reservadas
   ------------------------------- */
/* Tipos */
"int"       { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"char"      { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"float"     { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"double"    { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"void"      { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"short"     { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"long"      { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"signed"    { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"unsigned"  { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"struct"    { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"union"     { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"enum"      { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
"typedef"   { printf("PALABRA_RESERVADA_TIPO en linea %d: %s\n", line_num, yytext); }
/* Control de flujo */
"if"        { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"else"      { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"while"     { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"for"       { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"do"        { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"switch"    { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"case"      { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"default"   { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"break"     { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"continue"  { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"goto"      { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
/* Calificadores / almacenamiento */
"const"     { printf("PALABRA_RESERVADA_CALIFICADOR en linea %d: %s\n", line_num, yytext); }
"volatile"  { printf("PALABRA_RESERVADA_CALIFICADOR en linea %d: %s\n", line_num, yytext); }
"static"    { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
"extern"    { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
"auto"      { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
"register"  { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
/* Otros */
"sizeof"    { printf("PALABRA_RESERVADA_OTRO en linea %d: %s\n", line_num, yytext); }
"return"    { printf("PALABRA_RESERVADA_OTRO en linea %d: %s\n", line_num, yytext); }
"#include"  { printf("PALABRA_RESERVADA_PREPRODUCION en linea %d: %s\n", line_num, yytext); }
"#define"   { printf("PALABRA_RESERVADA_PREPRODUCION en linea %d: %s\n", line_num, yytext); }
"#ifdef"    { printf("PALABRA_RESERVADA_PREPRODUCION en linea %d: %s\n", line_num, yytext); }
"#ifndef"   { printf("PALABRA_RESERVADA_PREPRODUCION en linea %d: %s\n", line_num, yytext); }
"#endif"    { printf("PALABRA_RESERVADA_PREPRODUCION en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Identificadores
   ------------------------------- */
{ID_START}{ID_CONT}*            { printf("IDENTIFICADOR en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Operadores
   ------------------------------- */
/* Aritméticos */
"+"|"-"|"*"|"/"|"%"              { printf("OPERADOR_ARITMETICO en linea %d: %s\n", line_num, yytext); }
/* Unarios */
"++"|"--"                        { printf("OPERADOR_INCREMENTO en linea %d: %s\n", line_num, yytext); }
/* Asignación */
"="                              { printf("OPERADOR_ASIGNACION en linea %d: %s\n", line_num, yytext); }
"+="|"-="|"*="|"/="|"%="         { printf("OPERADOR_ASIGNACION_COMPUESTA en linea %d: %s\n", line_num, yytext); }
"<<="|">>="|"&="|"^="|"|="       { printf("OPERADOR_ASIGNACION_COMPUESTA en linea %d: %s\n", line_num, yytext); }
/* Relacionales */
"<"|">"|"<="|">="                { printf("OPERADOR_RELACIONAL en linea %d: %s\n", line_num, yytext); }
/* Igualdad */
"=="|"!="                        { printf("OPERADOR_IGUALDAD en linea %d: %s\n", line_num, yytext); }
/* Lógicos */
"&&"|"||"|"!"                    { printf("OPERADOR_LOGICO en linea %d: %s\n", line_num, yytext); }
/* Bit a bit */
"&"|"|"|"^"|"~"                  { printf("OPERADOR_BITWISE en linea %d: %s\n", line_num, yytext); }
"<<"|">>"                        { printf("OPERADOR_DESPLAZAMIENTO en linea %d: %s\n", line_num, yytext); }
/* Condicional ternario */
"?"|":"                          { printf("OPERADOR_CONDICIONAL_TERNARIO en linea %d: %s\n", line_num, yytext); }
/* Acceso a miembros */
"."|"->"                         { printf("OPERADOR_ACCESO en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Puntuación
   ------------------------------- */
";"|","|"("|")"|"{"|"}"|"["|"]"         { printf("PUNTUACION en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Espacios en blanco
   ------------------------------- */
[ \t\r]+                        { /* ignorar */ }

/* -------------------------------
   Errores léxicos
   ------------------------------- */
/* Constante octal inválida */
0[0-7]*[89][0-9a-zA-Z_]*            { fprintf(stderr, "ERROR_LEXICO: Constante octal invalida '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Constante hexadecimal inválida */
0[xX][0-9a-fA-F]*[0-9a-zA-Z_]+      { fprintf(stderr, "ERROR_LEXICO: Constante hexadecimal invalida '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Constante real inválida */
{DIGIT}+"."{DIGIT}*[a-zA-Z_]+[0-9a-zA-Z_]* { fprintf(stderr, "ERROR_LEXICO: Constante real invalida '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Constante decimal inválida: dígito seguido de letra no permitida */
{DIGIT}+([a-zA-Z][a-zA-Z0-9_]*)     { fprintf(stderr, "ERROR_LEXICO: Constante decimal invalida '%s' en linea %d\n", yytext, line_num); exit(1); }
/* String o char sin cerrar */
\"([^"\n]|\\.)*$                    { fprintf(stderr, "ERROR_LEXICO: String sin cerrar '%s' en linea %d\n", yytext, line_num); exit(1); }
\'([^'\n]|\\.)*$                    { fprintf(stderr, "ERROR_LEXICO: Char sin cerrar '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Comentario sin cerrar */
"/*"([^*]|\*+[^*/])*$               { fprintf(stderr, "ERROR_LEXICO: Comentario '%s' sin cerrar en linea %d\n", yytext, line_num); exit(1); }
/* Cualquier otro carácter inválido */
.                                   { fprintf(stderr, "ERROR_LEXICO: Caracter no reconocido '%s' en linea %d\n", yytext, line_num); exit(1); }

%%

int yywrap(void) { return 1; }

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