%option noyywrap

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int line_num = 1;

extern int errorCount;

void actualizarLocationsNuevaFila() {
    yylloc.first_column = yylloc.last_column = 1;
    yylloc.first_line++;
    yylloc.last_line++;
}

void actualizarLocationsColumnas() {
    yylloc.first_column = yylloc.last_column;
    yylloc.last_column += yyleng;
}
%}

DIGIT       [0-9]
OCTAL_DIGIT [0-7]
HEX_DIGIT   [0-9a-fA-F]
HEX_PREFIX  [xX]
ID_START    [a-zA-Z_]
ID_CONT     [a-zA-Z0-9_]

%%

\n  { 
    actualizarLocationsNuevaFila();
    line_num++; 
}

"//"[^\n]*  { 
    actualizarLocationsColumnas();
}

"/*"([^*]|\*+[^*/])*\*+\/  { 
    /* Contar saltos de línea dentro del comentario multilínea */
    for (int i = 0; i < yyleng; i++) {
        if (yytext[i] == '\n') {
            line_num++;
            actualizarLocationsNuevaFila();
        }
    }
    actualizarLocationsColumnas();
}

\"(\\.|[^\"\\])*\"  { 
    actualizarLocationsColumnas();
    yylval.id = strdup(yytext); 
    return STRING_LITERAL; 
}

\'(\\.|[^'\\])\'  { 
    actualizarLocationsColumnas();
    yylval.charval = yytext[1]; 
    return CONST_CHAR; 
}

"int"|"char"|"float"|"double"|"void"|"short"|"long"|"signed"|"unsigned"|"struct"|"union"|"enum"  { 
    actualizarLocationsColumnas();
    yylval.id = strdup(yytext); 
    return TIPO_DATO;
}

"if"        { actualizarLocationsColumnas(); return IF; }
"else"      { actualizarLocationsColumnas(); return ELSE; }
"while"     { actualizarLocationsColumnas(); return WHILE; }
"for"       { actualizarLocationsColumnas(); return FOR; }
"do"        { actualizarLocationsColumnas(); return DO; }
"switch"    { actualizarLocationsColumnas(); return SWITCH; }
"case"      { actualizarLocationsColumnas(); return CASE; }
"default"   { actualizarLocationsColumnas(); return DEFAULT; }
"break"     { actualizarLocationsColumnas(); return BREAK; }
"continue"  { actualizarLocationsColumnas(); return CONTINUE; }
"goto"      { actualizarLocationsColumnas(); return GOTO; }

"const"     { actualizarLocationsColumnas(); return CONST; }
"volatile"  { actualizarLocationsColumnas(); return VOLATILE; }

"static"    { actualizarLocationsColumnas(); return STATIC; }
"extern"    { actualizarLocationsColumnas(); return EXTERN; }
"auto"      { actualizarLocationsColumnas(); return AUTO; }
"register"  { actualizarLocationsColumnas(); return REGISTER; }

"typedef"   { actualizarLocationsColumnas(); return TYPEDEF; }
"sizeof"    { actualizarLocationsColumnas(); return SIZEOF; }
"return"    { actualizarLocationsColumnas(); return RETURN; }

"#"[ \t]*include[ \t]*<[^>]+> { actualizarLocationsColumnas(); return INCLUDE; }
"#"[ \t]*include[ \t]*\"[^\"]+\" { actualizarLocationsColumnas(); return INCLUDE; }
"#define"   { actualizarLocationsColumnas(); return DEFINE; }
"#ifdef"    { actualizarLocationsColumnas(); return IFDEF; }
"#ifndef"   { actualizarLocationsColumnas(); return IFNDEF; }
"#endif"    { actualizarLocationsColumnas(); return ENDIF; }

{ID_START}{ID_CONT}*  { 
    actualizarLocationsColumnas();
    yylval.id = strdup(yytext); 
    return IDENTIFICADOR; 
}

"<<"        { actualizarLocationsColumnas(); return SHIFT_IZQ; }
">>"        { actualizarLocationsColumnas(); return SHIFT_DER; }
"<<="       { actualizarLocationsColumnas(); return ASIG_SHIFT_IZQ; }
">>="       { actualizarLocationsColumnas(); return ASIG_SHIFT_DER; }
"++"        { actualizarLocationsColumnas(); return INCREMENTO; }
"--"        { actualizarLocationsColumnas(); return DECREMENTO; }
"+="        { actualizarLocationsColumnas(); return ASIG_SUMA; }
"-="        { actualizarLocationsColumnas(); return ASIG_RESTA; }
"*="        { actualizarLocationsColumnas(); return ASIG_MULT; }
"/="        { actualizarLocationsColumnas(); return ASIG_DIV; }
"%="        { actualizarLocationsColumnas(); return ASIG_MOD; }
"&="        { actualizarLocationsColumnas(); return ASIG_AND; }
"^="        { actualizarLocationsColumnas(); return ASIG_XOR; }
"|="        { actualizarLocationsColumnas(); return ASIG_OR; }
"<="        { actualizarLocationsColumnas(); return LE_OP; }
">="        { actualizarLocationsColumnas(); return GE_OP; }
"=="        { actualizarLocationsColumnas(); return EQ_OP; }
"!="        { actualizarLocationsColumnas(); return NE_OP; }
"&&"        { actualizarLocationsColumnas(); return AND_OP; }
"||"        { actualizarLocationsColumnas(); return OR_OP; }
"->"        { actualizarLocationsColumnas(); return PTR_OP; }

"+"         { actualizarLocationsColumnas(); return '+'; }
"-"         { actualizarLocationsColumnas(); return '-'; }
"*"         { actualizarLocationsColumnas(); return '*'; }
"/"         { actualizarLocationsColumnas(); return '/'; }
"%"         { actualizarLocationsColumnas(); return '%'; }
"="         { actualizarLocationsColumnas(); return '='; }
"<"         { actualizarLocationsColumnas(); return '<'; }
">"         { actualizarLocationsColumnas(); return '>'; }
"!"         { actualizarLocationsColumnas(); return '!'; }
"&"         { actualizarLocationsColumnas(); return '&'; }
"|"         { actualizarLocationsColumnas(); return '|'; }
"^"         { actualizarLocationsColumnas(); return '^'; }
"~"         { actualizarLocationsColumnas(); return '~'; }
"?"         { actualizarLocationsColumnas(); return '?'; }
":"         { actualizarLocationsColumnas(); return ':'; }
"."         { actualizarLocationsColumnas(); return '.'; }

";"         { actualizarLocationsColumnas(); return ';'; }
","         { actualizarLocationsColumnas(); return ','; }
"("         { actualizarLocationsColumnas(); return '('; }
")"         { actualizarLocationsColumnas(); return ')'; }
"{"         { actualizarLocationsColumnas(); return '{'; }
"}"         { actualizarLocationsColumnas(); return '}'; }
"["         { actualizarLocationsColumnas(); return '['; }
"]"         { actualizarLocationsColumnas(); return ']'; }

[ \t\r]+    { 
    actualizarLocationsColumnas();
}

0   { 
    actualizarLocationsColumnas();
    yylval.intval = 0; 
    return CONST_INT; 
}

0{HEX_PREFIX}{HEX_DIGIT}+  { 
    actualizarLocationsColumnas();
    yylval.intval = strtol(yytext, NULL, 16); 
    return CONST_INT; 
}

0{OCTAL_DIGIT}+  { 
    actualizarLocationsColumnas();
    yylval.intval = strtol(yytext, NULL, 8); 
    return CONST_INT; 
}

{DIGIT}+  { 
    actualizarLocationsColumnas();
    yylval.intval = atoi(yytext); 
    return CONST_INT; 
}

{DIGIT}+"."{DIGIT}+([eE][+-]?{DIGIT}+)?  { 
    actualizarLocationsColumnas();
    yylval.realval = atof(yytext); 
    return CONST_REAL; 
}

.   { 
    fprintf(stderr, "ERROR_LEXICO: Caracter no reconocido '%s' <linea: %d - columna: %d>\n", 
            yytext, yylloc.first_line, yylloc.first_column); 
    exit(EXIT_FAILURE); 
}

%%