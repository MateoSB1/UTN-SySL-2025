%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int line_num;
extern char *yytext;
extern FILE *yyin;

void yyerror(const char *s);
void add_variable(char *name, char *type);
void add_function(char *name, char *return_type, char *params);
char* add_param(char *existing, char *type, char *name);

int error_count = 0;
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
%token INCLUDE DEFINE IFDEF IFNDEF ENDIF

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
%left '+' '-'
%left '*' '/' '%'
%right '!' UMINUS
%right '='

/* Dangling else */
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

/* No terminales con tipo */
%type <id> declaracion tipo parametros lista_parametros

%%

programa:
      lista_declaraciones lista_sentencias_opt
    | error { 
        yyerror("Estructura de programa inválida"); 
        yyerrok; 
      }
    ;

preprocessor_directiva:
    INCLUDE 
  | DEFINE
  | IFDEF
  | IFNDEF
  | ENDIF
;

lista_declaraciones:
      /* vacío */
    | lista_declaraciones declaracion
    | lista_declaraciones preprocessor_directiva
    | lista_declaraciones error ';' {
        yyerror("Error en declaración - continuando análisis");
        yyerrok;
      }
;

lista_sentencias_opt:
      /* vacío */ { }
    | lista_sentencias
    ;

lista_sentencias:
      sentencia
    | lista_sentencias sentencia
    | lista_sentencias error ';' { 
        yyerror("Error en sentencia - se esperaba ';'"); 
        yyerrok; 
      }
    ;

sentencia:
      ';'
    | expresion ';'
    | IDENTIFICADOR '=' expresion ';'
    | IF '(' expresion ')' sentencia %prec LOWER_THAN_ELSE
    | IF '(' expresion ')' sentencia ELSE sentencia
    | IF '(' error ')' sentencia { 
        yyerror("Error en condición de IF - expresión inválida"); 
        yyerrok; 
      }
    | IF error sentencia { 
        yyerror("Error en estructura IF - se esperaba '(' después de IF"); 
        yyerrok; 
      }
    | WHILE '(' expresion ')' sentencia
    | WHILE '(' error ')' sentencia { 
        yyerror("Error en condición de WHILE - expresión inválida"); 
        yyerrok; 
      }
    | WHILE error sentencia { 
        yyerror("Error en estructura WHILE - se esperaba '(' después de WHILE"); 
        yyerrok; 
      }
    | DO sentencia WHILE '(' expresion ')' ';'
    | DO sentencia WHILE '(' error ')' ';' { 
        yyerror("Error en condición de DO-WHILE - expresión inválida"); 
        yyerrok; 
      }
    | FOR '(' for_init_opt ';' expresion_opt ';' expresion_opt ')' sentencia
    | FOR '(' error ')' sentencia { 
        yyerror("Error en estructura FOR - formato inválido"); 
        yyerrok; 
      }
    | RETURN expresion_opt ';'
    | RETURN error ';' { 
        yyerror("Error en sentencia RETURN - expresión inválida"); 
        yyerrok; 
      }
    | compound_statement
    | error ';' { 
        yyerror("Sentencia inválida - recuperando en ';'"); 
        yyerrok; 
      }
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
    | '{' error '}' { 
        yyerror("Error dentro del bloque - contenido inválido"); 
        yyerrok; 
      }
    | '{' block_items_opt error { 
        yyerror("Error en bloque - falta llave de cierre '}'"); 
        yyerrok; 
      }
    ;

block_items_opt:
      /* vacío */ { }
    | block_items
    ;

block_items:
      block_item
    | block_items block_item
    | block_items error { 
        yyerror("Error en elemento del bloque"); 
        yyerrok; 
      }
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
    | IDENTIFICADOR error assignment_expression { 
        yyerror("Error en asignación - operador inválido"); 
        yyerrok; 
      }
    ;

logical_or_expression:
      logical_and_expression
    | logical_or_expression OR_OP logical_and_expression
    | logical_or_expression OR_OP error { 
        yyerror("Error después de operador '||' - expresión inválida"); 
        yyerrok; 
      }
    ;

logical_and_expression:
      bitwise_or_expression
    | logical_and_expression AND_OP bitwise_or_expression
    | logical_and_expression AND_OP error { 
        yyerror("Error después de operador '&&' - expresión inválida"); 
        yyerrok; 
      }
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
    | equality_expression EQ_OP error { 
        yyerror("Error después de operador '==' - expresión inválida"); 
        yyerrok; 
      }
    | equality_expression NE_OP error { 
        yyerror("Error después de operador '!=' - expresión inválida"); 
        yyerrok; 
      }
    ;

relational_expression:
      additive_expression
    | relational_expression '<' additive_expression
    | relational_expression '>' additive_expression
    | relational_expression LE_OP additive_expression
    | relational_expression GE_OP additive_expression
    ;

additive_expression:
      multiplicative_expression
    | additive_expression '+' multiplicative_expression
    | additive_expression '-' multiplicative_expression
    | additive_expression '+' error { 
        yyerror("Error después de operador '+' - expresión inválida"); 
        yyerrok; 
      }
    | additive_expression '-' error { 
        yyerror("Error después de operador '-' - expresión inválida"); 
        yyerrok; 
      }
    ;

multiplicative_expression:
      unary_expression
    | multiplicative_expression '*' unary_expression
    | multiplicative_expression '/' unary_expression
    | multiplicative_expression '%' unary_expression
    | multiplicative_expression '*' error { 
        yyerror("Error después de operador '*' - expresión inválida"); 
        yyerrok; 
      }
    | multiplicative_expression '/' error { 
        yyerror("Error después de operador '/' - expresión inválida"); 
        yyerrok; 
      }
    ;

unary_expression:
      primary_expression
    | '-' unary_expression %prec UMINUS
    | '!' unary_expression
    | '-' error { 
        yyerror("Error después de operador unario '-' - expresión inválida"); 
        yyerrok; 
      }
    | '!' error { 
        yyerror("Error después de operador '!' - expresión inválida"); 
        yyerrok; 
      }
    ;

primary_expression:
      IDENTIFICADOR
    | CONST_INT
    | CONST_REAL
    | CONST_CHAR
    | STRING_LITERAL
    | '(' expresion ')'
    | '(' error ')' { 
        yyerror("Error en expresión entre paréntesis"); 
        yyerrok; 
      }
    | '(' expresion error { 
        yyerror("Error en expresión - falta paréntesis de cierre ')'"); 
        yyerrok; 
      }
    ;

declaracion:
      tipo IDENTIFICADOR ';' { add_variable($2, $1); }
    | tipo IDENTIFICADOR '(' parametros ')' ';' { add_function($2, $1, $4); }
    | tipo error ';' { 
        yyerror("Error en declaración - identificador inválido"); 
        yyerrok; 
      }
    | tipo IDENTIFICADOR error ';' { 
        yyerror("Error en declaración de variable - formato inválido"); 
        yyerrok; 
      }
    | tipo IDENTIFICADOR '(' parametros error { 
        yyerror("Error en declaración de función - falta ')' o ';'"); 
        yyerrok; 
      }
    ;

tipo:
      TIPO_DATO { 
        $$ = $1; 
      }
    ;


parametros:
      /* vacío */ { $$ = NULL; }
    | lista_parametros
    ;

lista_parametros:
      tipo IDENTIFICADOR { $$ = add_param(NULL, $1, $2); }
    | lista_parametros ',' tipo IDENTIFICADOR { $$ = add_param($1, $3, $4); }
    | lista_parametros ',' error { 
        yyerror("Error en lista de parámetros - declaración inválida"); 
        yyerrok; 
      }
    | error { 
        yyerror("Error en parámetro - formato inválido"); 
        yyerrok; 
        $$ = NULL; 
      }
    ;

%%

void yyerror(const char *s) {
    error_count++;
    fprintf(stderr, "ERROR_SINTACTICO [Línea: %d - Columna: %d]: %s", 
            yylloc.first_line, yylloc.first_column, s);
    if (yytext && yytext[0] != '\0') {
        fprintf(stderr, " (cerca de '%s')", yytext);
    }
    fprintf(stderr, "\n");
}

void add_variable(char *name, char *type) {
    printf("  [INFO] Variable declarada: '%s' de tipo '%s' (línea %d)\n", 
           name, type, line_num);
}

void add_function(char *name, char *return_type, char *params) {
    printf("  [INFO] Función declarada: '%s' retorna '%s' (línea %d)\n", 
           name, return_type, line_num);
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