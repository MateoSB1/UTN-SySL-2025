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
void add_function(char *name, char *return_type, ParamInfo *params, int param_count);
void parse_params_list(const char *params_str, ParamInfo *params, int *count);
void check_function_call(char *name, int arg_count, char **arg_types);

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
    struct {
        char **types;
        int count;
    } arg_list;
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
%type <id> tipo parametros lista_parametros expresion assignment_expression 
%type <id> logical_or_expression logical_and_expression bitwise_or_expression
%type <id> bitwise_xor_expression bitwise_and_expression equality_expression
%type <id> relational_expression shift_expression additive_expression
%type <id> multiplicative_expression unary_expression postfix_expression
%type <id> primary_expression
%type <arg_list> argument_list argument_list_opt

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
      tipo IDENTIFICADOR ';' { 
          add_variable($2, $1); 
      }
    | tipo IDENTIFICADOR '(' parametros ')' ';' { 
          ParamInfo params[MAX_PARAMS];
          int param_count = 0;
          if ($4) parse_params_list($4, params, &param_count);
          add_function($2, $1, params, param_count); 
      }
    | tipo IDENTIFICADOR '(' parametros ')' compound_statement { 
          ParamInfo params[MAX_PARAMS];
          int param_count = 0;
          if ($4) parse_params_list($4, params, &param_count);
          add_function($2, $1, params, param_count); 
      }
    | tipo IDENTIFICADOR '(' error ')' ';' {
          yyerror("Error en lista de parámetros de función");
          yyerrok;
      }
    | tipo IDENTIFICADOR '(' error ')' compound_statement {
          yyerror("Error en lista de parámetros de función");
          yyerrok;
      }
    | sentencia
    | IDENTIFICADOR IDENTIFICADOR ';' {
          yyerror("Tipo de dato no válido o no reconocido");
          yyerrok;
      }
    | IDENTIFICADOR IDENTIFICADOR '(' parametros ')' ';' {
          yyerror("Tipo de dato no válido o no reconocido en declaración de función");
          yyerrok;
      }
    | tipo error ';' { 
          yyerror("Error en declaración - identificador o sintaxis inválida"); 
          yyerrok; 
      }
    ;

tipo:
      TIPO_DATO { $$ = $1; }
    ;

parametros:
      /* vacío */ { $$ = NULL; }
    | lista_parametros
    ;

lista_parametros:
      tipo IDENTIFICADOR { 
          $$ = malloc(256);
          snprintf($$, 256, "%s %s", $1, $2);
      }
    | lista_parametros ',' tipo IDENTIFICADOR { 
          $$ = malloc(512);
          snprintf($$, 512, "%s, %s %s", $1, $3, $4);
      }
    | lista_parametros tipo IDENTIFICADOR {
          yyerror("Error en lista de parámetros - falta coma ','");
          $$ = NULL;
          yyerrok;
      }
    ;

compound_statement:
      '{' block_items_opt '}'
    | '{' block_items_opt error { 
          yyerror("Error en bloque - falta llave de cierre '}'"); 
          yyerrok; 
      }
    | '{' error '}' { 
          yyerror("Error dentro del bloque - contenido inválido"); 
          yyerrok; 
      }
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
    | error ';' {
          yyerror("Error en sentencia - recuperando en ';'");
          yyerrok;
      }
    ;

declaracion_local:
      tipo IDENTIFICADOR ';' { add_variable($2, $1); }
    | IDENTIFICADOR IDENTIFICADOR ';' {
          yyerror("Tipo de dato no válido o no reconocido");
          yyerrok;
      }
    | tipo error ';' { 
          yyerror("Error en declaración local"); 
          yyerrok; 
      }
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
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          } else if (tipoExpr && !are_types_compatible(tipoVar, tipoExpr)) {
              fprintf(stderr,
                  "ERROR_SEMANTICO [Línea: %d]: Asignación incompatible: '%s' es '%s', se intenta asignar '%s'.\n",
                  yylloc.first_line, $1, tipoVar, tipoExpr);
              semantic_errors++;
          }

          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_SUMA assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_RESTA assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_MULT assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_DIV assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_MOD assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    ;

logical_or_expression:
      logical_and_expression { $$ = $1; }
    | logical_or_expression OR_OP logical_and_expression {
          $$ = strdup("int"); // Resultado de operación lógica
      }
    ;

logical_and_expression:
      bitwise_or_expression { $$ = $1; }
    | logical_and_expression AND_OP bitwise_or_expression {
          $$ = strdup("int");
      }
    ;

bitwise_or_expression:
      bitwise_xor_expression { $$ = $1; }
    | bitwise_or_expression '|' bitwise_xor_expression {
          $$ = strdup(get_operation_result_type($1, $3, "|"));
      }
    ;

bitwise_xor_expression:
      bitwise_and_expression { $$ = $1; }
    | bitwise_xor_expression '^' bitwise_and_expression {
          $$ = strdup(get_operation_result_type($1, $3, "^"));
      }
    ;

bitwise_and_expression:
      equality_expression { $$ = $1; }
    | bitwise_and_expression '&' equality_expression {
          $$ = strdup(get_operation_result_type($1, $3, "&"));
      }
    ;

equality_expression:
      relational_expression { $$ = $1; }
    | equality_expression EQ_OP relational_expression {
          $$ = strdup("int");
      }
    | equality_expression NE_OP relational_expression {
          $$ = strdup("int");
      }
    ;

relational_expression:
      shift_expression { $$ = $1; }
    | relational_expression '<' shift_expression {
          $$ = strdup("int");
      }
    | relational_expression '>' shift_expression {
          $$ = strdup("int");
      }
    | relational_expression LE_OP shift_expression {
          $$ = strdup("int");
      }
    | relational_expression GE_OP shift_expression {
          $$ = strdup("int");
      }
    ;

shift_expression:
      additive_expression { $$ = $1; }
    | shift_expression SHIFT_IZQ additive_expression {
          $$ = strdup($1);
      }
    | shift_expression SHIFT_DER additive_expression {
          $$ = strdup($1);
      }
    ;

additive_expression:
      multiplicative_expression { $$ = $1; }
    | additive_expression '+' multiplicative_expression {
          const char *result_type = get_operation_result_type($1, $3, "+");
          $$ = strdup(result_type);
      }
    | additive_expression '-' multiplicative_expression {
          const char *result_type = get_operation_result_type($1, $3, "-");
          $$ = strdup(result_type);
      }
    ;

multiplicative_expression:
      unary_expression { $$ = $1; }
    | multiplicative_expression '*' unary_expression {
          const char *result_type = get_operation_result_type($1, $3, "*");
          $$ = strdup(result_type);
      }
    | multiplicative_expression '/' unary_expression {
          const char *result_type = get_operation_result_type($1, $3, "/");
          $$ = strdup(result_type);
      }
    | multiplicative_expression '%' unary_expression {
          // Módulo solo aplica a enteros
          if (strcmp($1, "float") == 0 || strcmp($1, "double") == 0 ||
              strcmp($3, "float") == 0 || strcmp($3, "double") == 0) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Operador módulo no válido para tipos flotantes.\n",
                      yylloc.first_line);
              semantic_errors++;
          }
          $$ = strdup("int");
      }
    ;

unary_expression:
      postfix_expression { $$ = $1; }
    | INCREMENTO IDENTIFICADOR {
          if (!is_declared(&symbol_table, $2)) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n",
                      yylloc.first_line, $2);
              semantic_errors++;
          }
          const char *t = get_symbol_type(&symbol_table, $2);
          $$ = t ? strdup(t) : strdup("int");
      }
    | DECREMENTO IDENTIFICADOR {
          if (!is_declared(&symbol_table, $2)) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n",
                      yylloc.first_line, $2);
              semantic_errors++;
          }
          const char *t = get_symbol_type(&symbol_table, $2);
          $$ = t ? strdup(t) : strdup("int");
      }
    | '-' unary_expression %prec UMINUS {
          $$ = strdup($2);
      }
    | '!' unary_expression {
          $$ = strdup("int");
      }
    | '~' unary_expression {
          $$ = strdup($2);
      }
    | '&' unary_expression {
          $$ = strdup("int"); // Simplificación: devolvemos int para punteros
      }
    | '*' unary_expression {
          $$ = strdup("int"); // Simplificación para dereferencia
      }
    ;

postfix_expression:
      primary_expression { $$ = $1; }
    | postfix_expression '[' expresion ']' {
          $$ = strdup($1);
      }
    | postfix_expression '(' argument_list_opt ')' {
          // Verificar llamada a función
          Symbol *func = get_symbol(&symbol_table, $1);
          if (!func) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función '%s' no declarada.\n",
                      yylloc.first_line, $1);
              semantic_errors++;
              $$ = strdup("int");
          } else if (func->kind != SYM_FUNC) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: '%s' no es una función.\n",
                      yylloc.first_line, $1);
              semantic_errors++;
              $$ = strdup("int");
          } else {
              // Verificar cantidad de parámetros
              if (func->param_count != $3.count) {
                  fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función '%s' espera %d parámetros, se proporcionaron %d.\n",
                          yylloc.first_line, $1, func->param_count, $3.count);
                  semantic_errors++;
              } else {
                  // Verificar tipos de parámetros
                  for (int i = 0; i < func->param_count; i++) {
                      if (!are_types_compatible(func->params[i].type, $3.types[i])) {
                          fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Parámetro %d de función '%s': se esperaba '%s', se proporcionó '%s'.\n",
                                  yylloc.first_line, i+1, $1, func->params[i].type, $3.types[i]);
                          semantic_errors++;
                      }
                  }
              }
              $$ = strdup(func->type); // Retorna el tipo de retorno de la función
          }
      }
    | postfix_expression '.' IDENTIFICADOR {
          $$ = strdup("int"); // Simplificación
      }
    | postfix_expression PTR_OP IDENTIFICADOR {
          $$ = strdup("int"); // Simplificación
      }
    | postfix_expression INCREMENTO {
          $$ = strdup($1);
      }
    | postfix_expression DECREMENTO {
          $$ = strdup($1);
      }
    ;

argument_list_opt:
      /* vacío */ { 
          $$.types = NULL;
          $$.count = 0;
      }
    | argument_list
    ;

argument_list:
      assignment_expression {
          $$.types = malloc(sizeof(char*) * 10);
          $$.types[0] = strdup($1);
          $$.count = 1;
      }
    | argument_list ',' assignment_expression {
          $$.types = realloc($1.types, sizeof(char*) * ($1.count + 1));
          $$.types[$1.count] = strdup($3);
          $$.count = $1.count + 1;
      }
    ;

primary_expression:
      IDENTIFICADOR {
          if (!is_declared(&symbol_table, $1)) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' usada sin declarar.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          const char *t = get_symbol_type(&symbol_table, $1);
          $$ = t ? strdup(t) : strdup("int");
      }
    | CONST_INT { $$ = strdup("int"); }
    | CONST_REAL { $$ = strdup("float"); }
    | CONST_CHAR { $$ = strdup("char"); }
    | STRING_LITERAL { $$ = strdup("char"); } // Strings son char* en C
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

void parse_params_list(const char *params_str, ParamInfo *params, int *count) {
    *count = 0;
    if (!params_str || strlen(params_str) == 0) return;
    
    char *str_copy = strdup(params_str);
    char *token = strtok(str_copy, ",");
    
    while (token && *count < MAX_PARAMS) {
        // Eliminar espacios iniciales
        while (*token == ' ') token++;
        
        // Buscar el último espacio para separar tipo y nombre
        char *last_space = strrchr(token, ' ');
        if (last_space) {
            *last_space = '\0';
            params[*count].type = strdup(token);
            params[*count].name = strdup(last_space + 1);
            (*count)++;
        }
        
        token = strtok(NULL, ",");
    }
    
    free(str_copy);
}

void add_variable(char *name, char *type) {
    if (is_declared(&symbol_table, name)) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' ya declarada.\n", 
                yylloc.first_line, name);
        semantic_errors++;
        return;
    }
    add_symbol(&symbol_table, name, type, SYM_VAR);
    printf("  [INFO] Variable declarada: '%s' de tipo '%s' (línea %d)\n", 
           name, type, yylloc.first_line);
}

void add_function(char *name, char *return_type, ParamInfo *params, int param_count) {
    if (is_declared(&symbol_table, name)) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función '%s' ya declarada.\n", 
                yylloc.first_line, name);
        semantic_errors++;
        return;
    }
    add_function_with_params(&symbol_table, name, return_type, params, param_count);
    printf("  [INFO] Función declarada: '%s' retorna '%s' con %d parámetros (línea %d)\n", 
           name, return_type, param_count, yylloc.first_line);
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