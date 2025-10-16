%{
#include<stdio.h>
#include<string.h>

extern int yylex();
int yyerror(char*);
int yywrap(){
    return 1;
}
%}

%error-verbose // Mejora los mensajes de errores

%union {
    char* cadena;
    int numero;
}

%token <cadena> IDENTIFICADOR
%token <cadena> TIPO_DATO


%start input

%%

input: /*vacio*/
    | input line
    ;

line: '\n'
    | declaVarSimples '\n' { printf("Declaración correcta de variable simple: %s\n", $<cadena>1); }
    ;

declaVarSimples: TIPO_DATO IDENTIFICADOR ';'  {
    $<cadena>$ = (char *)malloc(strlen($1) + strlen($2) + 3);
    strcpy($<cadena>$, $<cadena>1);
    strcat($<cadena>$,  " ");
    strcat($<cadena>$, $<cadena>2);
    strcat($<cadena>$,  ";");
}
    ;

%%

int yyerror(char *mensaje) {
    printf("Error: %s\n", mensaje);
    return 0;
}

int main() {
    #if YYDEBUG
        yydebug = 1;
    #endif
    printf("Ingrese una declaración de una variable simple:\n");
    yyparse();
}