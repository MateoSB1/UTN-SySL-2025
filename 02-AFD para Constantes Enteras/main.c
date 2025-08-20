#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "main.h"

typedef enum {q0, q1, q2, q3, q4, q5, q6} Estado;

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

void imprimir_palabra(const char *palabra) {
    printf("Palabra leida: %s\n", palabra);
}

int es_valida(const char *palabra) {
    Estado estado = q0;
    for (int i = 0; palabra[i] != '\0'; i++) {
        char c = palabra[i];
        switch (estado) {
            case q0:
                if (c == '0') estado = q2;
                else if (c >= '1' && c <= '9') estado = q1;
                else estado = q6;
                break;

            case q1: // decimal
                if (c >= '0' && c <= '9') estado = q1;
                else estado = q6;
                break;

            case q2: // "0"
                if (c >= '0' && c <= '7') estado = q3;
                else if (c == 'x' || c == 'X') estado = q4;
                else estado = q6;
                break;

            case q3: // octal
                if (c >= '0' && c <= '7') estado = q3;
                else estado = q6;
                break;

            case q4: // después de "0x" o "0X"
                if (c >= '0' && c <= '9') estado = q5;
                else if ((c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')) estado = q5;
                else estado = q6;
                break;

            case q5: // hexadecimal
                if (c >= '0' && c <= '9') estado = q5;
                else if ((c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')) estado = q5;
                else estado = q6;
                break;

            case q6: // estado de rechazo
                estado = q6;
                break;
        }
    }
    return (estado == q1 || estado == q2 || estado == q3 || estado == q5);
}

void validar_palabra(const char *palabra) {
    if (es_valida(palabra)) printf("%s es válida\n", palabra);
    else printf("%s es inválida\n", palabra);
}

int main(int argCte, char *argVec[]) {
    if (argCte != 2) {
        fprintf(stderr, "Uso: %s <archivo_entrada>\n", argVec[0]);
        return 1;
    }

    leer_archivo(argVec[1], validar_palabra);
    return 0;
}
