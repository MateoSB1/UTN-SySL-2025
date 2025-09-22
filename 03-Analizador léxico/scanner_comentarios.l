%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int line_num = 1;
%}

%option noyywrap

/* Definiciones de patrones reutilizables */
DIGIT       [0-9]              /* Cualquier dígito del 0-9 */
OCTAL_DIGIT [0-7]              /* Dígitos válidos para números octales */
HEX_DIGIT   [0-9a-fA-F]        /* Dígitos válidos para números hexadecimales */
HEX_PREFIX  [xX]               /* Prefijo para números hexadecimales */
NON_OCTAL_DIGIT [89]           /* Dígitos inválidos en números octales */
ID_START    [a-zA-Z_]          /* Caracteres válidos para iniciar identificadores */
ID_CONT     [a-zA-Z0-9_]       /* Caracteres válidos dentro de identificadores */

%%

/* -------------------------------
   Control de líneas y comentarios
   ------------------------------- */
\n                              { line_num++; }
"//"[^\n]*                      { /* comentario de línea */ }
"/*"([^*]|\*+[^*/])*\*+\/       { /* comentario multilínea */ }


/* -------------------------------
   Constantes y literales
   ------------------------------- */
/* Literal cadena: "texto con posibles escapes" */
\"(\\.|[^\"\\])*\"              { printf("LITERAL_CADENA en linea %d: %s\n", line_num, yytext); }
/* Constante carácter: 'c' o '\n' */
\'(\\.|[^'\\])\'                { printf("CONSTANTE_CARACTER en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Palabras reservadas
   ------------------------------- */
/* Tipos de datos */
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
/* Calificadores y almacenamiento */
"const"     { printf("PALABRA_RESERVADA_CALIFICADOR en linea %d: %s\n", line_num, yytext); }
"volatile"  { printf("PALABRA_RESERVADA_CALIFICADOR en linea %d: %s\n", line_num, yytext); }
"static"    { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
"extern"    { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
"auto"      { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
"register"  { printf("PALABRA_RESERVADA_ALMACENAMIENTO en linea %d: %s\n", line_num, yytext); }
/* Otros */
"sizeof"    { printf("PALABRA_RESERVADA_OTRO en linea %d: %s\n", line_num, yytext); }
"return"    { printf("PALABRA_RESERVADA_OTRO en linea %d: %s\n", line_num, yytext); }
/* Directivas del preprocesador */
"#include"  { printf("PALABRA_RESERVADA_PREPRODUCCION en linea %d: %s\n", line_num, yytext); }
"#define"   { printf("PALABRA_RESERVADA_PREPRODUCCION en linea %d: %s\n", line_num, yytext); }
"#ifdef"    { printf("PALABRA_RESERVADA_PREPRODUCCION en linea %d: %s\n", line_num, yytext); }
"#ifndef"   { printf("PALABRA_RESERVADA_PREPRODUCCION en linea %d: %s\n", line_num, yytext); }
"#endif"    { printf("PALABRA_RESERVADA_PREPRODUCCION en linea %d: %s\n", line_num, yytext); }


/* -------------------------------
   Identificadores
   ------------------------------- */
{ID_START}{ID_CONT}*             { printf("IDENTIFICADOR en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Operadores (orden importante para precedencia)
   ------------------------------- */
/* Operadores aritméticos básicos */
"+"|"-"|"*"|"/"|"%"              { printf("OPERADOR_ARITMETICO en linea %d: %s\n", line_num, yytext); }
/* Operadores de incremento/decremento */
"++"|"--"                        { printf("OPERADOR_INCREMENTO en linea %d: %s\n", line_num, yytext); }
/* Operador de asignación simple */
"="                              { printf("OPERADOR_ASIGNACION en linea %d: %s\n", line_num, yytext); }
/* Operadores de asignación compuesta */
"+="|"-="|"*="|"/="|"%="         { printf("OPERADOR_ASIGNACION_COMPUESTA en linea %d: %s\n", line_num, yytext); }
"<<="|">>="|"&="|"^="|"|="       { printf("OPERADOR_ASIGNACION_COMPUESTA en linea %d: %s\n", line_num, yytext); }
/* Operadores relacionales */
"<"|">"|"<="|">="                { printf("OPERADOR_RELACIONAL en linea %d: %s\n", line_num, yytext); }
/* Operadores de igualdad */
"=="|"!="                        { printf("OPERADOR_IGUALDAD en linea %d: %s\n", line_num, yytext); }
/* Operadores lógicos */
"&&"|"||"|"!"                    { printf("OPERADOR_LOGICO en linea %d: %s\n", line_num, yytext); }
/* Operadores bit a bit */
"&"|"|"|"^"|"~"                  { printf("OPERADOR_BITWISE en linea %d: %s\n", line_num, yytext); }
/* Operadores de desplazamiento */
"<<"|">>"                        { printf("OPERADOR_DESPLAZAMIENTO en linea %d: %s\n", line_num, yytext); }
/* Operador condicional ternario */
"?"|":"                          { printf("OPERADOR_CONDICIONAL_TERNARIO en linea %d: %s\n", line_num, yytext); }
/* Operadores de acceso a miembros */
"."|"->"                         { printf("OPERADOR_ACCESO en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Puntuación y delimitadores
   ------------------------------- */
";"|","|"("|")"|"{"|"}"|"["|"]"         { printf("PUNTUACION en linea %d: %s\n", line_num, yytext); }


/* -------------------------------
   Espacios en blanco (ignorar)
   ------------------------------- */
[ \t\r]+                        { /* ignorar espacios, tabs y retornos de carro */ }

/* -------------------------------
   Constantes numéricas (ORDEN CRÍTICO)
   IMPORTANTE: Las reglas más específicas deben ir primero
   ------------------------------- */
/* Constantes reales: 3.14, 1.23e10, 4.56E-15 */
{DIGIT}+"."{DIGIT}+([eE][+-]?{DIGIT}+)?     { printf("CONSTANTE_REAL en linea %d: %s\n", line_num, yytext); }
/* Constantes hexadecimales: 0xFF, 0x123ABC */
0{HEX_PREFIX}{HEX_DIGIT}+                   { printf("CONSTANTE_ENTERA_HEXA en linea %d: %s\n", line_num, yytext); }
/* Constantes octales: 0123, 0777 */
0{OCTAL_DIGIT}+                             { printf("CONSTANTE_ENTERA_OCTAL en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Detección de errores léxicos (ORDEN CRÍTICO)
   IMPORTANTE: Deben ir antes de las reglas generales de constantes
   ------------------------------- */
/* Error: Constante octal con dígitos inválidos (8 o 9) */
0{OCTAL_DIGIT}*{NON_OCTAL_DIGIT}{ID_CONT}*  { fprintf(stderr, "ERROR_LEXICO: Constante octal invalida '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Error: Constante hexadecimal mal formada */
0{HEX_PREFIX}{HEX_DIGIT}*{ID_CONT}+         { fprintf(stderr, "ERROR_LEXICO: Constante hexadecimal invalida '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Error: Constante real mal formada */
{DIGIT}+"."{DIGIT}*{ID_START}+{ID_CONT}*    { fprintf(stderr, "ERROR_LEXICO: Constante real invalida '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Error: Constante decimal seguida de letras */
{DIGIT}+({ID_START}{ID_CONT}*)              { fprintf(stderr, "ERROR_LEXICO: Constante decimal invalida '%s' en linea %d\n", yytext, line_num); exit(1); }

/* Constantes decimales: 123, 456 (DEBE IR DESPUÉS de las reglas de error) */
{DIGIT}+                                    { printf("CONSTANTE_ENTERA_DECIMAL en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Otros errores léxicos
   ------------------------------- */
/* Error: String sin cerrar */
\"([^"\n]|\\.)*$                            { fprintf(stderr, "ERROR_LEXICO: String sin cerrar '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Error: Char sin cerrar */
\'([^'\n]|\\.)*$                            { fprintf(stderr, "ERROR_LEXICO: Char sin cerrar '%s' en linea %d\n", yytext, line_num); exit(1); }
/* Error: Comentario multilínea sin cerrar */
"/*"([^*]|\*+[^*/])*$                       { fprintf(stderr, "ERROR_LEXICO: Comentario '%s' sin cerrar en linea %d\n", yytext, line_num); exit(1); }
/* Error: Cualquier carácter no reconocido */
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