%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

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


\"(\\.|[^\"\\])*\"              { yylval.id = strdup(yytext); return STRING_LITERAL; }
\'(\\.|[^'\\])\'                { yylval.charval = yytext[1]; return CONST_CHAR; }


"int"|"char"|"float"|"double"|"void"|"short"|"long"|"signed"|"unsigned"|"struct"|"union"|"enum"  { 
    yylval.id = strdup(yytext); 
    return TIPO_DATO;
}

"if"        { return IF; }
"else"      { return ELSE; }
"while"     { return WHILE; }
"for"       { return FOR; }
"do"        { return DO; }
"switch"    { return SWITCH; }
"case"      { return CASE; }
"default"   { return DEFAULT; }
"break"     { return BREAK; }
"continue"  { return CONTINUE; }
"goto"      { return GOTO; }

"const"     { return CONST; }
"volatile"  { return VOLATILE; }

"static"    { return STATIC; }
"extern"    { return EXTERN; }
"auto"      { return AUTO; }
"register"  { return REGISTER; }

"typedef"   { return TYPEDEF; }
"sizeof"    { return SIZEOF; }
"return"    { return RETURN; }

"#include"  { return INCLUDE; }
"#define"   { return DEFINE; }
"#ifdef"    { return IFDEF; }
"#ifndef"   { return IFNDEF; }
"#endif"    { return ENDIF; }

{ID_START}{ID_CONT}*            { yylval.id = strdup(yytext); return IDENTIFICADOR; }


"<<"        { return SHIFT_IZQ; }
">>"        { return SHIFT_DER; }
"<<="       { return ASIG_SHIFT_IZQ; }
">>="       { return ASIG_SHIFT_DER; }
"++"        { return INCREMENTO; }
"--"        { return DECREMENTO; }
"+="        { return ASIG_SUMA; }
"-="        { return ASIG_RESTA; }
"*="        { return ASIG_MULT; }
"/="        { return ASIG_DIV; }
"%="        { return ASIG_MOD; }
"&="        { return ASIG_AND; }
"^="        { return ASIG_XOR; }
"|="        { return ASIG_OR; }
"<="        { return LE_OP; }
">="        { return GE_OP; }
"=="        { return EQ_OP; }
"!="        { return NE_OP; }
"&&"        { return AND_OP; }
"||"        { return OR_OP; }
"->"        { return PTR_OP; }


"+"         { return '+'; }
"-"         { return '-'; }
"*"         { return '*'; }
"/"         { return '/'; }
"%"         { return '%'; }
"="         { return '='; }
"<"         { return '<'; }
">"         { return '>'; }
"!"         { return '!'; }
"&"         { return '&'; }
"|"         { return '|'; }
"^"         { return '^'; }
"~"         { return '~'; }
"?"         { return '?'; }
":"         { return ':'; }
"."         { return '.'; }

";"         { return ';'; }
","         { return ','; }
"("         { return '('; }
")"         { return ')'; }
"{"         { return '{'; }
"}"         { return '}'; }
"["         { return '['; }
"]"         { return ']'; }



[ \t\r]+                        { /* ignorar espacios en blanco */ }

0                                           { yylval.intval = 0; return CONST_INT; }
0{HEX_PREFIX}{HEX_DIGIT}+                   { yylval.intval = strtol(yytext, NULL, 0); return CONST_INT; }
0{OCTAL_DIGIT}+                             { yylval.intval = strtol(yytext, NULL, 8); return CONST_INT; }
{DIGIT}+                                    { yylval.intval = atoi(yytext); return CONST_INT; }
{DIGIT}+"."{DIGIT}+([eE][+-]?{DIGIT}+)?     { yylval.realval = atof(yytext); return CONST_REAL; }

.                                           { fprintf(stderr, "ERROR_LEXICO: Caracter no reconocido '%s' en linea %d\n", yytext, line_num); exit(1); }

%%