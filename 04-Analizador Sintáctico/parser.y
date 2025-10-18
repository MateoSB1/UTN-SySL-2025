%{
#include <stdio.h>
#include <stdlib.h>
extern int yylex();
extern int line_num;
void yyerror(const char *s);
%}

/* Tipos de valor semántico */
%union {
    char *id;
    int intval;
    double realval;
    char charval;
}

/* Tokens */
%token <id> IDENTIFICADOR
%token INT CHAR FLOAT DOUBLE VOID RETURN
%token IF ELSE WHILE FOR DO
%token <intval> CONST_INT
%token <realval> CONST_REAL
%token <charval> CONST_CHAR
%token <id> STRING_LITERAL

/* Precedencia y asociatividad */
%left "||"
%left "&&"
%left '|'
%left '^'
%left '&'
%left "==" "!="
%left '<' '>' "<=" ">="
%left '+' '-'
%left '*' '/' '%'
%right "!" UMINUS
%right '=' 

/* Dangling else */
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

/* No terminales con tipo */
%type <id> declaracion tipo parametros lista_parametros

%%

programa:
      lista_declaraciones lista_sentencias_opt
    ;

lista_declaraciones:
      /* vacío */ { }
    | lista_declaraciones declaracion
    | declaracion
    ;

lista_sentencias_opt:
      /* vacío */ { }
    | lista_sentencias
    ;

lista_sentencias:
      sentencia
    | lista_sentencias sentencia
    ;

sentencia:
      ';'
    | expresion ';'
    | IDENTIFICADOR '=' expresion ';'
    | IF '(' expresion ')' sentencia %prec LOWER_THAN_ELSE
    | IF '(' expresion ')' sentencia ELSE sentencia
    | WHILE '(' expresion ')' sentencia
    | DO sentencia WHILE '(' expresion ')' ';'
    | FOR '(' for_init_opt ';' expresion_opt ';' expresion_opt ')' sentencia
    | RETURN expresion_opt ';'
    | compound_statement
    ;

expresion_opt:
      /* vacío */ { }
    | expresion
    ;

for_init_opt:
      /* vacío */ { }
    | declaracion
    | expresion
    ;

compound_statement:
      '{' block_items_opt '}'
    ;

block_items_opt:
      /* vacío */ { }
    | block_items
    ;

block_items:
      block_item
    | block_items block_item
    ;

block_item:
      declaracion
    | sentencia
    ;

expresion:
      assignment_expression
    ;

assignment_expression:
      logical_or_expression
    | IDENTIFICADOR '=' assignment_expression
    ;

logical_or_expression:
      logical_and_expression
    | logical_or_expression "||" logical_and_expression
    ;

logical_and_expression:
      bitwise_or_expression
    | logical_and_expression "&&" bitwise_or_expression
    ;

bitwise_or_expression:
      bitwise_xor_expression
    | bitwise_or_expression '|' bitwise_xor_expression
    ;

bitwise_xor_expression:
      bitwise_and_expression
    | bitwise_xor_expression '^' bitwise_and_expression
    ;

bitwise_and_expression:
      equality_expression
    | bitwise_and_expression '&' equality_expression
    ;

equality_expression:
      relational_expression
    | equality_expression "==" relational_expression
    | equality_expression "!=" relational_expression
    ;

relational_expression:
      additive_expression
    | relational_expression '<' additive_expression
    | relational_expression '>' additive_expression
    | relational_expression "<=" additive_expression
    | relational_expression ">=" additive_expression
    ;

additive_expression:
      multiplicative_expression
    | additive_expression '+' multiplicative_expression
    | additive_expression '-' multiplicative_expression
    ;

multiplicative_expression:
      unary_expression
    | multiplicative_expression '*' unary_expression
    | multiplicative_expression '/' unary_expression
    | multiplicative_expression '%' unary_expression
    ;

unary_expression:
      primary_expression
    | '-' unary_expression %prec UMINUS
    | '!' unary_expression
    ;

primary_expression:
      IDENTIFICADOR
    | CONST_INT
    | CONST_REAL
    | CONST_CHAR
    | STRING_LITERAL
    | '(' expresion ')'
    ;

declaracion:
      tipo IDENTIFICADOR ';' { add_variable($2, $1); }
    | tipo IDENTIFICADOR '(' parametros ')' ';' { add_function($2, $1, $4); }
    ;

tipo:
      INT { $$ = "int"; }
    | CHAR { $$ = "char"; }
    | FLOAT { $$ = "float"; }
    | DOUBLE { $$ = "double"; }
    | VOID { $$ = "void"; }
    ;

parametros:
      /* vacío */ { $$ = NULL; }
    | lista_parametros
    ;

lista_parametros:
      tipo IDENTIFICADOR { $$ = add_param(NULL, $1, $2); }
    | lista_parametros ',' tipo IDENTIFICADOR { $$ = add_param($1, $3, $4); }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "ERROR_SINTACTICO en linea %d: %s\n", line_num, s);
    exit(1);
}