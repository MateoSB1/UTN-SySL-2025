#include <stdio.h>
#include <stdlib.h>

extern int yyparse();   // Declarado en el parser
extern FILE *yyin;      // Usado por flex/bison

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Uso: %s <archivo_fuente>\n", argv[0]);
        return 1;
    }

    yyin = fopen(argv[1], "r");
    if (!yyin) {
        perror("No se pudo abrir el archivo");
        return 1;
    }

    printf("Analizando %s...\n", argv[1]);

    int resultado = yyparse();

    if (resultado == 0)
        printf("✔ Análisis sintáctico exitoso.\n");
    else
        printf("❌ Error sintáctico detectado.\n");

    fclose(yyin);
    return resultado;
}
