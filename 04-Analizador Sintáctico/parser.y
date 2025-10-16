%{
#include <stdio.h>
#include <stdlib.h>
#include "symbol_table.h"  // Manejo de tabla de símbolos
extern int yylex();
extern int line_num;
void yyerror(const char *s);
%}

%union {
    char* id;
}

%token <id> IDENTIFICADOR
%token INT CHAR FLOAT DOUBLE VOID
%token RETURN

%%

programa:
      lista_declaraciones
    ;

lista_declaraciones:
      declaracion
    | lista_declaraciones declaracion
    ;

declaracion:
      tipo IDENTIFICADOR ';'  { add_variable($2, $1); }
    | tipo IDENTIFICADOR '(' parametros ')' ';' { add_function($2, $1, $4); }
    ;

tipo:
      INT      { $$ = "int"; }
    | CHAR     { $$ = "char"; }
    | FLOAT    { $$ = "float"; }
    | DOUBLE   { $$ = "double"; }
    | VOID     { $$ = "void"; }
    ;

parametros:
      /* vacío */ { $$ = NULL; }
    | lista_parametros
    ;

lista_parametros:
      tipo IDENTIFICADOR { $$ = add_param(NULL, $1, $2); }
    | lista_parametros ',' tipo IDENTIFICADOR { $$ = add_param($1, $3, $4); }
    ;

lista_sentencias:
      sentencia
    | lista_sentencias sentencia
    ;

sentencia:
      IDENTIFICADOR '=' CONSTANTE_ENTERA_DECIMAL ';'
    | IDENTIFICADOR '=' IDENTIFICADOR ';'
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "ERROR_SINTACTICO en linea %d: %s\n", line_num, s);
    exit(1);
}
