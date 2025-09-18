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
"/*"([^*]*"*"*([^/*][^*]*"*"*)*)"*/"   { /* comentario multilínea */ }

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
/* Control */
"if"        { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"else"      { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"while"     { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
"for"       { printf("PALABRA_RESERVADA_CONTROL en linea %d: %s\n", line_num, yytext); }
/* Otros */
"return"    { printf("PALABRA_RESERVADA_OTRO en linea %d: %s\n", line_num, yytext); }
"#include"  { printf("PALABRA_RESERVADA_PREPROC en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Identificadores
   ------------------------------- */
{ID_START}{ID_CONT}*            { printf("IDENTIFICADOR en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Operadores
   ------------------------------- */
/* Comparación */
"=="|"!="|">="|"<="             { printf("OPERADOR_COMPARACION en linea %d: %s\n", line_num, yytext); }
/* Relacionales */
">"|"<"                         { printf("OPERADOR_RELACIONAL en linea %d: %s\n", line_num, yytext); }
/* Aritméticos */
"+"|"-"|"*"|"/"                 { printf("OPERADOR_ARITMETICO en linea %d: %s\n", line_num, yytext); }
/* Lógicos */
"!"|"&&"|"||"                   { printf("OPERADOR_LOGICO en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Puntuación
   ------------------------------- */
";"|","|"("|")"|"{"|"}"         { printf("PUNTUACION en linea %d: %s\n", line_num, yytext); }

/* -------------------------------
   Espacios en blanco
   ------------------------------- */
[ \t\r]+                        { /* ignorar */ }

/* -------------------------------
   Errores léxicos básicos
   ------------------------------- */
/* String o char sin cerrar */
\"([^\\n\\]|\\.)*$              { fprintf(stderr, "ERROR_LEXICO: String sin cerrar en linea %d\n", line_num); exit(1); }
\'([^\\n\\]|\\.)*$              { fprintf(stderr, "ERROR_LEXICO: Char sin cerrar en linea %d\n", line_num); exit(1); }
/* Cualquier otro carácter inválido */
.                               { fprintf(stderr, "ERROR_LEXICO: Caracter no reconocido '%s' en linea %d\n", yytext, line_num); exit(1); }

%%

int yywrap(void) { return 1; }
