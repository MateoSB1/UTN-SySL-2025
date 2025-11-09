%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symbol_table.h"

extern int yylex();
extern int line_num;
extern char *yytext;
extern FILE *yyin;

void yyerror(const char *s);
void add_variable(char *name, char *type);
void add_function(char *name, char *return_type, char *params);
char* add_param(char *existing, char *type, char *name);

/* Tabla de símbolos global */
SymbolTable symbol_table;

/* Contadores globales */
int error_count = 0;
int semantic_errors = 0;
int last_error_line = -1;
%}

%define parse.error verbose
%locations

/* Tipos de valor semántico */
%union {
    char *id;
    int intval;
    double realval;
    char charval;
}

/* Tokens con tipos */
%token <id> IDENTIFICADOR STRING_LITERAL TIPO_DATO
%token <intval> CONST_INT
%token <realval> CONST_REAL
%token <charval> CONST_CHAR

/* Palabras reservadas */
%token IF ELSE WHILE FOR DO RETURN
%token SWITCH CASE DEFAULT BREAK CONTINUE GOTO
%token CONST VOLATILE
%token STATIC EXTERN AUTO REGISTER
%token TYPEDEF SIZEOF

/* Operadores multi-carácter */
%token SHIFT_IZQ SHIFT_DER 
%token EQ_OP NE_OP LE_OP GE_OP 
%token AND_OP OR_OP
%token INCREMENTO DECREMENTO PTR_OP
%token ASIG_SUMA ASIG_RESTA ASIG_MULT ASIG_DIV ASIG_MOD
%token ASIG_AND ASIG_XOR ASIG_OR ASIG_SHIFT_IZQ ASIG_SHIFT_DER

/* Precedencia y asociatividad */
%left OR_OP
%left AND_OP
%left '|'
%left '^'
%left '&'
%left EQ_OP NE_OP
%left '<' '>' LE_OP GE_OP
%left SHIFT_IZQ SHIFT_DER
%left '+' '-'
%left '*' '/' '%'
%right '!' '~' UMINUS
%right '=' ASIG_SUMA ASIG_RESTA ASIG_MULT ASIG_DIV ASIG_MOD ASIG_AND ASIG_XOR ASIG_OR ASIG_SHIFT_IZQ ASIG_SHIFT_DER

/* Dangling else */
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

/* No terminales con tipo */
%type <id> tipo parametros lista_parametros expresion assignment_expression logical_or_expression primary_expression

%%

programa:
      unidades_traduccion
    | error { yyerror("Error en estructura del programa"); yyerrok; }
    ;

unidades_traduccion:
      unidad_traduccion
    | unidades_traduccion unidad_traduccion
    ;

unidad_traduccion:
      declaracion_externa
    | error ';' { yyerror("Error en declaración - recuperando en ';'"); yyerrok; }
    | error '}' { yyerror("Error en bloque - recuperando en '}'"); yyerrok; }
    ;

declaracion_externa:
      tipo IDENTIFICADOR ';' { add_variable($2, $1); }
    | tipo IDENTIFICADOR '(' parametros ')' ';' { add_function($2, $1, $4); }
    | tipo IDENTIFICADOR '(' parametros ')' compound_statement { add_function($2, $1, $4); }
    | tipo IDENTIFICADOR '(' error ')' ';' { yyerror("Error en lista de parámetros de función"); yyerrok; }
    | tipo IDENTIFICADOR '(' error ')' compound_statement { yyerror("Error en lista de parámetros de función"); yyerrok; }
    | sentencia
    | IDENTIFICADOR IDENTIFICADOR ';' { yyerror("Tipo de dato no válido o no reconocido"); yyerrok; }
    | IDENTIFICADOR IDENTIFICADOR '(' parametros ')' ';' { yyerror("Tipo de dato no válido o no reconocido en declaración de función"); yyerrok; }
    | tipo error ';' { yyerror("Error en declaración - identificador o sintaxis inválida"); yyerrok; }
    ;

tipo:
      TIPO_DATO { $$ = $1; }
    ;

parametros:
      /* vacío */ { $$ = NULL; }
    | lista_parametros
    ;

lista_parametros:
      tipo IDENTIFICADOR { $$ = add_param(NULL, $1, $2); }
    | lista_parametros ',' tipo IDENTIFICADOR { $$ = add_param($1, $3, $4); }
    | lista_parametros tipo IDENTIFICADOR { yyerror("Error en lista de parámetros - falta coma ','"); $$ = NULL; yyerrok; }
    ;

compound_statement:
      '{' block_items_opt '}'
    | '{' block_items_opt error { yyerror("Error en bloque - falta llave de cierre '}'"); yyerrok; }
    | '{' error '}' { yyerror("Error dentro del bloque - contenido inválido"); yyerrok; }
    ;

block_items_opt:
      /* vacío */
    | block_items
    ;

block_items:
      block_item
    | block_items block_item
    ;

block_item:
      declaracion_local
    | sentencia
    | error ';' { yyerror("Error en sentencia - recuperando en ';'"); yyerrok; }
    ;

declaracion_local:
      tipo IDENTIFICADOR ';' { add_variable($2, $1); }
    | IDENTIFICADOR IDENTIFICADOR ';' { yyerror("Tipo no válido"); yyerrok; }
    | tipo error ';' { yyerror("Error en declaración local"); yyerrok; }
    ;

sentencia:
      ';'
    | expresion ';'
    | IF '(' expresion ')' sentencia %prec LOWER_THAN_ELSE
    | IF '(' expresion ')' sentencia ELSE sentencia
    | WHILE '(' expresion ')' sentencia
    | DO sentencia WHILE '(' expresion ')' ';'
    | FOR '(' for_init_opt ';' expresion_opt ';' expresion_opt ')' sentencia
    | RETURN expresion_opt ';'
    | compound_statement
    ;

expresion_opt:
      /* vacío */
    | expresion
    ;

for_init_opt:
      /* vacío */
    | tipo IDENTIFICADOR { add_variable($2, $1); }
    | expresion
    ;

expresion:
      assignment_expression { $$ = $1; }
    | expresion ',' assignment_expression { $$ = $3; }
    ;

assignment_expression:
      logical_or_expression { $$ = $1; }
    | IDENTIFICADOR '=' assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          const char *tipoExpr = $3;

          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", yylloc.first_line, $1);
              semantic_errors++;
          }

          if (tipoVar && tipoExpr && strcmp(tipoVar, tipoExpr) != 0) {
              fprintf(stderr,
                  "ERROR_SEMANTICO [Línea: %d]: Asignación incompatible: '%s' es '%s', se intenta asignar '%s'.\n",
                  yylloc.first_line, $1, tipoVar, tipoExpr);
              semantic_errors++;
          }

          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    ;

logical_or_expression:
      primary_expression { $$ = $1; }
    ;

primary_expression:
      IDENTIFICADOR {
          if (!is_declared(&symbol_table, $1)) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' usada sin declarar.\n", yylloc.first_line, $1);
              semantic_errors++;
          }
          const char *t = get_symbol_type(&symbol_table, $1);
          $$ = t ? strdup(t) : strdup("int");
      }
    | CONST_INT { $$ = strdup("int"); }
    | CONST_REAL { $$ = strdup("float"); }
    | CONST_CHAR { $$ = strdup("char"); }
    | STRING_LITERAL { $$ = strdup("string"); }
    | '(' expresion ')' { $$ = $2; }
    ;

%%

/* ======================= C CODE ======================= */

void yyerror(const char *s) {
    if (yylloc.first_line == last_error_line) return;
    last_error_line = yylloc.first_line;
    error_count++;
    fprintf(stderr, "ERROR_SINTACTICO [Línea: %d]: %s (cerca de '%s')\n",
            yylloc.first_line, s, yytext);
}

void add_variable(char *name, char *type) {
    if (is_declared(&symbol_table, name)) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' ya declarada.\n", yylloc.first_line, name);
        semantic_errors++;
        return;
    }
    add_symbol(&symbol_table, name, type, SYM_VAR);
    printf("  [INFO] Variable declarada: '%s' de tipo '%s' (línea %d)\n", name, type, yylloc.first_line);
}

void add_function(char *name, char *return_type, char *params) {
    if (is_declared(&symbol_table, name)) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función '%s' ya declarada.\n", yylloc.first_line, name);
        semantic_errors++;
        return;
    }
    add_symbol(&symbol_table, name, return_type, SYM_FUNC);
    printf("  [INFO] Función declarada: '%s' retorna '%s' (línea %d)\n", name, return_type, yylloc.first_line);
    if (params) printf("         Parámetros: %s\n", params);
}

char* add_param(char *existing, char *type, char *name) {
    static char buffer[1024];
    if (existing == NULL) snprintf(buffer, sizeof(buffer), "%s %s", type, name);
    else snprintf(buffer, sizeof(buffer), "%s, %s %s", existing, type, name);
    return strdup(buffer);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "Uso: %s <archivo>\n", argv[0]);
        return 1;
    }

    FILE *f = fopen(argv[1], "r");
    if (!f) { perror("No se pudo abrir el archivo"); return 1; }

    init_symbol_table(&symbol_table);
    yyin = f;

    printf("=== Iniciando análisis de: %s ===\n\n", argv[1]);
    int parse_result = yyparse();
    fclose(f);

    printf("\n=== Resultado del análisis ===\n");
    if (parse_result == 0 && error_count == 0)
        printf("✓ Análisis sintáctico finalizado: archivo válido.\n");
    else
        printf("✗ Errores sintácticos detectados: %d\n", error_count);

    printf("\n=== Resultado del análisis semántico ===\n");
    print_symbol_table(&symbol_table);
    if (semantic_errors > 0)
        printf("✗ Se detectaron %d errores semánticos.\n", semantic_errors);
    else
        printf("✓ Sin errores semánticos.\n");

    return 0;
}