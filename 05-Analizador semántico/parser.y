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

int error_count = 0;
int last_error_line = -1;
%}

%error-verbose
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
%type <id> tipo parametros lista_parametros

%%

programa:
      unidades_traduccion
    | error { 
        yyerror("Error en estructura del programa"); 
        yyerrok; 
      }
    ;

unidades_traduccion:
      unidad_traduccion
    | unidades_traduccion unidad_traduccion
    ;

unidad_traduccion:
      declaracion_externa
    | error ';' {
        yyerror("Error en declaración - recuperando en ';'");
        yyerrok;
      }
    | error '}' {
        yyerror("Error en bloque - recuperando en '}'");
        yyerrok;
      }
    ;

declaracion_externa:
      tipo IDENTIFICADOR ';' { 
        add_variable($2, $1); 
      }
    | tipo IDENTIFICADOR '(' parametros ')' ';' { 
        add_function($2, $1, $4); 
      }
    | tipo IDENTIFICADOR '(' parametros ')' compound_statement { 
        add_function($2, $1, $4); 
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
      TIPO_DATO { 
        $$ = $1; 
      }
    ;

parametros:
      /* vacío */ { 
        $$ = NULL; 
      }
    | lista_parametros
    ;

lista_parametros:
      tipo IDENTIFICADOR { 
        $$ = add_param(NULL, $1, $2); 
      }
    | lista_parametros ',' tipo IDENTIFICADOR { 
        $$ = add_param($1, $3, $4); 
      }
    | lista_parametros tipo IDENTIFICADOR {
        yyerror("Error en lista de parámetros - falta coma ',' entre parámetros");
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
      tipo IDENTIFICADOR ';' { 
        add_variable($2, $1); 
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

sentencia:
      ';'
    | expresion ';'
    | IF '(' expresion ')' sentencia %prec LOWER_THAN_ELSE
    | IF '(' expresion ')' sentencia ELSE sentencia
    | IF '(' error ')' sentencia { 
        yyerror("Error en condición de IF - expresión inválida"); 
        yyerrok; 
      }
    | IF '(' expresion error { 
        yyerror("Error en IF - falta paréntesis de cierre ')'"); 
        yyerrok; 
      }
    | WHILE '(' expresion ')' sentencia
    | WHILE '(' error ')' sentencia { 
        yyerror("Error en condición de WHILE - expresión inválida"); 
        yyerrok; 
      }
    | WHILE '(' expresion error { 
        yyerror("Error en WHILE - falta paréntesis de cierre ')'"); 
        yyerrok; 
      }
    | DO sentencia WHILE '(' expresion ')' ';'
    | DO sentencia WHILE '(' error ')' ';' { 
        yyerror("Error en condición de DO-WHILE - expresión inválida"); 
        yyerrok; 
      }
    | DO sentencia WHILE '(' expresion error ';' { 
        yyerror("Error en DO-WHILE - falta paréntesis de cierre ')'"); 
        yyerrok; 
      }
    | FOR '(' for_init_opt ';' expresion_opt ';' expresion_opt ')' sentencia
    | FOR '(' error ')' sentencia { 
        yyerror("Error en estructura FOR"); 
        yyerrok; 
      }
    | RETURN expresion_opt ';'
    | compound_statement
    ;

expresion_opt:
      /* vacío */
    | expresion
    ;

for_init_opt:
      /* vacío */
    | tipo IDENTIFICADOR { 
        add_variable($2, $1); 
      }
    | expresion
    ;

expresion:
      assignment_expression
    | expresion ',' assignment_expression
    ;

assignment_expression:
      logical_or_expression
    | IDENTIFICADOR '=' assignment_expression
    | IDENTIFICADOR ASIG_SUMA assignment_expression
    | IDENTIFICADOR ASIG_RESTA assignment_expression
    | IDENTIFICADOR ASIG_MULT assignment_expression
    | IDENTIFICADOR ASIG_DIV assignment_expression
    | IDENTIFICADOR ASIG_MOD assignment_expression
    | IDENTIFICADOR ASIG_AND assignment_expression
    | IDENTIFICADOR ASIG_XOR assignment_expression
    | IDENTIFICADOR ASIG_OR assignment_expression
    | IDENTIFICADOR ASIG_SHIFT_IZQ assignment_expression
    | IDENTIFICADOR ASIG_SHIFT_DER assignment_expression
    | CONST_INT '=' assignment_expression {
        yyerror("Error: no se puede asignar a una constante numérica");
        yyerrok;
      }
    | CONST_REAL '=' assignment_expression {
        yyerror("Error: no se puede asignar a una constante numérica");
        yyerrok;
      }
    | CONST_CHAR '=' assignment_expression {
        yyerror("Error: no se puede asignar a una constante de tipo char");
        yyerrok;
      }
    | STRING_LITERAL '=' assignment_expression {
        yyerror("Error: no se puede asignar a un literal de cadena");
        yyerrok;
      }
    ;

logical_or_expression:
      logical_and_expression
    | logical_or_expression OR_OP logical_and_expression
    ;

logical_and_expression:
      bitwise_or_expression
    | logical_and_expression AND_OP bitwise_or_expression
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
    | equality_expression EQ_OP relational_expression
    | equality_expression NE_OP relational_expression
    ;

relational_expression:
      shift_expression
    | relational_expression '<' shift_expression
    | relational_expression '>' shift_expression
    | relational_expression LE_OP shift_expression
    | relational_expression GE_OP shift_expression
    ;

shift_expression:
      additive_expression
    | shift_expression SHIFT_IZQ additive_expression
    | shift_expression SHIFT_DER additive_expression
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
      postfix_expression
    | INCREMENTO IDENTIFICADOR
    | DECREMENTO IDENTIFICADOR
    | '-' unary_expression %prec UMINUS
    | '!' unary_expression
    | '~' unary_expression
    | '&' unary_expression
    | '*' unary_expression
    ;

postfix_expression:
      primary_expression
    | postfix_expression '[' expresion ']'
    | postfix_expression '(' argument_list_opt ')'
    | postfix_expression '.' IDENTIFICADOR
    | postfix_expression PTR_OP IDENTIFICADOR
    | postfix_expression INCREMENTO
    | postfix_expression DECREMENTO
    ;

argument_list_opt:
      /* vacío */
    | argument_list
    ;

argument_list:
      assignment_expression
    | argument_list ',' assignment_expression
    ;

primary_expression:
      IDENTIFICADOR
    | CONST_INT
    | CONST_REAL
    | CONST_CHAR
    | STRING_LITERAL
    | '(' expresion ')'
    ;

%%

void yyerror(const char *s) {
    /* Evitar múltiples errores en la misma línea */
    if (yylloc.first_line == last_error_line) {
        return;
    }
    
    last_error_line = yylloc.first_line;
    error_count++;
    
    fprintf(stderr, "ERROR_SINTACTICO [Línea: %d - Columna: %d]: %s", 
            yylloc.first_line, yylloc.first_column, s);
    if (yytext && yytext[0] != '\0') {
        fprintf(stderr, " (cerca de '%s')", yytext);
    }
    fprintf(stderr, "\n");
}

void add_variable(char *name, char *type) {
    /* Verificar si ya está declarada */
    if (is_declared(&symbol_table, name)) {
        fprintf(stderr, "ERROR_SEMANTICO [Línea: %d]: Variable '%s' ya fue declarada\n", 
                yylloc.first_line, name);
        error_count++;
        exit(1);  // Terminar al encontrar error semántico
    }
    
    /* Agregar a la tabla de símbolos */
    add_symbol_name(&symbol_table, name);
    printf("  [INFO] Variable declarada: '%s' de tipo '%s' (línea %d)\n", 
           name, type, yylloc.first_line);
}

void add_function(char *name, char *return_type, char *params) {
    printf("  [INFO] Función declarada: '%s' retorna '%s' (línea %d)\n", 
           name, return_type, yylloc.first_line);
    if (params) {
        printf("         Parámetros: %s\n", params);
    }
}

char* add_param(char *existing, char *type, char *name) {
    static char buffer[1024];
    if (existing == NULL) {
        snprintf(buffer, sizeof(buffer), "%s %s", type, name);
    } else {
        snprintf(buffer, sizeof(buffer), "%s, %s %s", existing, type, name);
    }
    return strdup(buffer);
}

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
    
    /* Inicializar tabla de símbolos */
    init_symbol_table(&symbol_table);
    
    yyin = f;
    
    yylloc.first_line = yylloc.last_line = 1;
    yylloc.first_column = yylloc.last_column = 1;
    
    printf("=== Iniciando análisis de: %s ===\n\n", argv[1]);
    
    int parse_result = yyparse();
    
    fclose(f);
    
    printf("\n=== Resultado del análisis ===\n");
    if (parse_result == 0 && error_count == 0) {
        printf("✓ Análisis sintáctico finalizado: archivo válido.\n");
        printf("  - Total de errores: 0\n");
        return 0;
    } else {
        printf("✗ Análisis sintáctico finalizado con errores.\n");
        printf("  - Total de errores detectados: %d\n", error_count);
        return 1;
    }
}