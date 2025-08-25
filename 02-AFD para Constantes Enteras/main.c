#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "main.h"
#include "afd.h"

void leer_archivo(const char *path, void (*procesar_palabra)(const char*)) {
    FILE *archivo = fopen(path, "r");
    if (archivo == NULL) {
        perror("Error al abrir el archivo");
        exit(1);
    }

    int c;
    char buffer[256];
    int indice = 0;

    while ((c = getc(archivo)) != EOF) {
        if (c == ',') {
            buffer[indice] = '\0';
            procesar_palabra(buffer);
            indice = 0;
        } else if (c != '\n' && c != '\r' && c != ' ') {
            buffer[indice++] = (char)c;
        }
    }

    if (indice > 0) {
        buffer[indice] = '\0';
        procesar_palabra(buffer);
    }

    fclose(archivo);
}

// void imprimir_palabra(const char *palabra) {
//     printf("Palabra leida: %s\n", palabra);
// }

void validar_palabra(const char *palabra) {
    Categoria cat = afd_categoria(palabra);
    switch (cat) {
        case CONST_DECIMAL:
            printf("%s es decimal\n", palabra);
            break;
        case CONST_CERO:
            printf("%s es cero\n", palabra);
            break;
        case CONST_OCTAL:
            printf("%s es octal\n", palabra);
            break;
        case CONST_HEXA:
            printf("%s es hexadecimal\n", palabra);
            break;
        default:
            printf("%s es invalida\n", palabra);
            break;
    }
}

int main(int argCte, char *argVec[]) {
    if (argCte != 2) {
        fprintf(stderr, "Uso: %s <archivo_entrada>\n", argVec[0]);
        return 1;
    }

    const char *path = argVec[1];
    FILE *f = fopen(path, "r");
    if (!f) {
        perror("Error al abrir archivo");
        return 1;
    }

    leer_archivo(argVec[1], validar_palabra);

    fclose(f);
    return 0;
}
