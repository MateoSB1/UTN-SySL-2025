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

SymbolTable symbol_table;
int error_count = 0;
int semantic_errors = 0;
int last_error_line = -1;
char *current_function_return_type = NULL;  // Tipo de retorno de la función actual
%}

%code requires {
    #include "symbol_table.h"
    
    typedef struct {
        ParamInfo params[MAX_PARAMS];
        int param_count;
    } FuncParamsInfo;
}

%define parse.error verbose
%locations

%union {
    char *id;
    int intval;
    double realval;
    char charval;
    struct {
        char **types;
        int count;
    } arg_list;
    FuncParamsInfo func_params;
}

%token <id> IDENTIFICADOR STRING_LITERAL TIPO_DATO
%token <intval> CONST_INT
%token <realval> CONST_REAL
%token <charval> CONST_CHAR

%token IF ELSE WHILE FOR DO RETURN
%token SWITCH CASE DEFAULT BREAK CONTINUE GOTO
%token CONST VOLATILE
%token STATIC EXTERN AUTO REGISTER
%token TYPEDEF SIZEOF

%token SHIFT_IZQ SHIFT_DER 
%token EQ_OP NE_OP LE_OP GE_OP 
%token AND_OP OR_OP
%token INCREMENTO DECREMENTO PTR_OP
%token ASIG_SUMA ASIG_RESTA ASIG_MULT ASIG_DIV ASIG_MOD
%token ASIG_AND ASIG_XOR ASIG_OR ASIG_SHIFT_IZQ ASIG_SHIFT_DER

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

%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

%type <id> tipo expresion assignment_expression expresion_opt
%type <id> logical_or_expression logical_and_expression bitwise_or_expression
%type <id> bitwise_xor_expression bitwise_and_expression equality_expression
%type <id> relational_expression shift_expression additive_expression
%type <id> multiplicative_expression unary_expression postfix_expression
%type <id> primary_expression parametros lista_parametros
%type <arg_list> argument_list argument_list_opt
%type <func_params> parametros_con_info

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
    | tipo IDENTIFICADOR '=' assignment_expression ';' {  /* NUEVA: Declaración con inicialización */
          add_variable($2, $1);
          const char *tipoExpr = $4;
          if (tipoExpr && !are_types_compatible($1, tipoExpr)) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Inicialización incompatible: '%s' es '%s', se intenta asignar '%s'.\n",
                      yylloc.first_line, $2, $1, tipoExpr);
              semantic_errors++;
          }
      }
    | tipo IDENTIFICADOR '[' CONST_INT ']' ';' {  /* NUEVA: Array */
          add_variable($2, $1);
          printf("  [INFO] Array declarado: '%s[%d]' de tipo '%s' (línea %d, scope %d)\n", 
                 $2, $4, $1, yylloc.first_line, symbol_table.current_scope);
      }
    | tipo IDENTIFICADOR '[' CONST_INT ']' '=' '{' initializer_list '}' ';' {  /* NUEVA: Array con init */
          add_variable($2, $1);
          printf("  [INFO] Array declarado e inicializado: '%s[%d]' de tipo '%s' (línea %d, scope %d)\n", 
                 $2, $4, $1, yylloc.first_line, symbol_table.current_scope);
      }
    | tipo IDENTIFICADOR '(' parametros_con_info ')' ';' { 
          add_function($2, $1, $4.params, $4.param_count);
      }
    | tipo IDENTIFICADOR '(' parametros_con_info ')' {
          add_function($2, $1, $4.params, $4.param_count);
          current_function_return_type = $1;
          enter_scope(&symbol_table);
          for (int i = 0; i < $4.param_count; i++) {
              add_symbol(&symbol_table, $4.params[i].name, $4.params[i].type, SYM_VAR);
          }
      } compound_statement {
          exit_scope(&symbol_table);
          current_function_return_type = NULL;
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

parametros_con_info:
      /* vacío */ { 
          $$.param_count = 0;
      }
    | lista_parametros {
          $$.param_count = 0;
          if ($1) parse_params_list($1, $$.params, &$$.param_count);
      }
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
      '{' {
          enter_scope(&symbol_table);
      } block_items_opt '}' {
          exit_scope(&symbol_table);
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
      tipo IDENTIFICADOR ';' { 
          add_variable($2, $1); 
      }
    | tipo IDENTIFICADOR '=' assignment_expression ';' {  /* NUEVA: Declaración local con init */
          add_variable($2, $1);
          const char *tipoExpr = $4;
          if (tipoExpr && !are_types_compatible($1, tipoExpr)) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Inicialización incompatible: '%s' es '%s', se intenta asignar '%s'.\n",
                      yylloc.first_line, $2, $1, tipoExpr);
              semantic_errors++;
          }
      }
    | tipo IDENTIFICADOR '[' CONST_INT ']' ';' {  /* NUEVA: Array local */
          add_variable($2, $1);
          printf("  [INFO] Array local declarado: '%s[%d]' de tipo '%s' (línea %d, scope %d)\n", 
                 $2, $4, $1, yylloc.first_line, symbol_table.current_scope);
      }
    | tipo IDENTIFICADOR '[' CONST_INT ']' '=' '{' initializer_list '}' ';' {  /* NUEVA */
          add_variable($2, $1);
          printf("  [INFO] Array local declarado e inicializado: '%s[%d]' de tipo '%s' (línea %d, scope %d)\n", 
                 $2, $4, $1, yylloc.first_line, symbol_table.current_scope);
      }
    | IDENTIFICADOR IDENTIFICADOR ';' {
          yyerror("Tipo de dato no válido o no reconocido");
          yyerrok;
      }
    | tipo error ';' { 
          yyerror("Error en declaración local"); 
          yyerrok; 
      }
    ;

/* NUEVA REGLA */
initializer_list:
      assignment_expression
    | initializer_list ',' assignment_expression
    ;

sentencia:
      ';'
    | expresion ';'
    | IF '(' expresion ')' sentencia %prec LOWER_THAN_ELSE
    | IF '(' expresion ')' sentencia ELSE sentencia
    | WHILE '(' expresion ')' sentencia
    | DO sentencia WHILE '(' expresion ')' ';'
    | FOR '(' for_init_opt ';' expresion_opt ';' expresion_opt ')' sentencia
    | SWITCH '(' expresion ')' '{' switch_body '}'  /* NUEVA */
    | BREAK ';'  /* NUEVA */
    | CONTINUE ';'  /* NUEVA */
    | RETURN expresion_opt ';' {
          // Validar tipo de retorno
          if (current_function_return_type != NULL) {
              const char *expr_type = $2;
              // Si la función retorna void, no debería haber expresión
              if (strcmp(current_function_return_type, "void") == 0 && expr_type != NULL) {
                  fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función 'void' no debe retornar un valor.\n",
                          yylloc.first_line);
                  semantic_errors++;
              }
              // Si la función NO retorna void, debe haber expresión y ser compatible
              else if (strcmp(current_function_return_type, "void") != 0) {
                  if (expr_type == NULL) {
                      fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función debe retornar un valor de tipo '%s'.\n",
                              yylloc.first_line, current_function_return_type);
                      semantic_errors++;
                  } else if (!are_types_compatible(current_function_return_type, expr_type)) {
                      fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Tipo de retorno incompatible: se esperaba '%s', se obtuvo '%s'.\n",
                              yylloc.first_line, current_function_return_type, expr_type);
                      semantic_errors++;
                  }
              }
          }
      }
    | compound_statement
    | GOTO IDENTIFICADOR ';'  /* NUEVA */
    | IDENTIFICADOR ':' sentencia  /* NUEVA: Label */
    ;

/* NUEVAS REGLAS para switch */
switch_body:
      /* vacío */
    | switch_body case_statement
    | switch_body default_statement
    ;

case_statement:
      CASE CONST_INT ':' sentencia
    | CASE CONST_CHAR ':' sentencia
    ;

default_statement:
      DEFAULT ':' sentencia
    ;

expresion_opt:
      /* vacío */ { $$ = NULL; }
    | expresion { $$ = $1; }
    ;

for_init_opt:
      /* vacío */
    | tipo IDENTIFICADOR { 
          add_variable($2, $1); 
      }
    | tipo IDENTIFICADOR '=' assignment_expression {  /* NUEVA: Init con valor en for */
          add_variable($2, $1);
          const char *tipoExpr = $4;
          if (tipoExpr && !are_types_compatible($1, tipoExpr)) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Inicialización incompatible en for: '%s' es '%s', se intenta asignar '%s'.\n",
                      yylloc.first_line, $2, $1, tipoExpr);
              semantic_errors++;
          }
      }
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
    | IDENTIFICADOR ASIG_AND assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_XOR assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_OR assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_SHIFT_IZQ assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | IDENTIFICADOR ASIG_SHIFT_DER assignment_expression {
          const char *tipoVar = get_symbol_type(&symbol_table, $1);
          if (!tipoVar) {
              fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' no declarada.\n", 
                      yylloc.first_line, $1);
              semantic_errors++;
          }
          $$ = tipoVar ? strdup(tipoVar) : strdup("int");
      }
    | logical_or_expression '?' expresion ':' assignment_expression {  /* NUEVA: Ternario */
          $$ = strdup(get_operation_result_type($3, $5, "?:"));
      }
    ;

logical_or_expression:
      logical_and_expression { $$ = $1; }
    | logical_or_expression OR_OP logical_and_expression {
          $$ = strdup("int");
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
          $$ = strdup("int");
      }
    | '*' unary_expression {
          $$ = strdup("int");
      }
    | SIZEOF unary_expression {  /* NUEVA */
          $$ = strdup("int");
      }
    | SIZEOF '(' tipo ')' {  /* NUEVA */
          $$ = strdup("int");
      }
    ;

postfix_expression:
      primary_expression { $$ = $1; }
    | postfix_expression '[' expresion ']' {
          $$ = strdup($1);
      }
    | IDENTIFICADOR '(' argument_list_opt ')' {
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
              if (func->param_count != $3.count) {
                  fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función '%s' espera %d parámetros, se proporcionaron %d.\n",
                          yylloc.first_line, $1, func->param_count, $3.count);
                  semantic_errors++;
              } else {
                  for (int i = 0; i < func->param_count; i++) {
                      if (!are_types_compatible(func->params[i].type, $3.types[i])) {
                          fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Parámetro %d de función '%s': se esperaba '%s', se proporcionó '%s'.\n",
                                  yylloc.first_line, i+1, $1, func->params[i].type, $3.types[i]);
                          semantic_errors++;
                      }
                  }
              }
              $$ = strdup(func->type);
          }
      }
    | postfix_expression '.' IDENTIFICADOR {
          $$ = strdup("int");
      }
    | postfix_expression PTR_OP IDENTIFICADOR {
          $$ = strdup("int");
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
    | STRING_LITERAL { $$ = strdup("char"); }
    | '(' expresion ')' { $$ = $2; }
    ;


%%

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
        while (*token == ' ') token++;
        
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
    if (is_declared_in_current_scope(&symbol_table, name)) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' ya declarada en este scope.\n", 
                yylloc.first_line, name);
        semantic_errors++;
        return;
    }
    add_symbol(&symbol_table, name, type, SYM_VAR);
    printf("  [INFO] Variable declarada: '%s' de tipo '%s' (línea %d, scope %d)\n", 
           name, type, yylloc.first_line, symbol_table.current_scope);
}

void add_function(char *name, char *return_type, ParamInfo *params, int param_count) {
    // Validar que main() retorne int
    if (strcmp(name, "main") == 0 && strcmp(return_type, "int") != 0) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: La función 'main' debe retornar 'int', no '%s'.\n", 
                yylloc.first_line, return_type);
        semantic_errors++;
        return;
    }
    
    if (symbol_table.current_scope == 0 && is_function_signature_declared(&symbol_table, name, params, param_count)) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Función '%s' con la misma firma ya declarada.\n", 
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

    cleanup_symbol_table(&symbol_table);
    
    // Retornar código de error si hubo errores sintácticos o semánticos
    return (error_count > 0 || semantic_errors > 0) ? 1 : 0;
}