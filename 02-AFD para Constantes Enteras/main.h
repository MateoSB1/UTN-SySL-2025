#ifndef INC_25_151_06_MAIN_H
#define INC_25_151_06_MAIN_H

#include <stdio.h>
void leer_archivo(const char *path, void (*procesar_palabra)(const char*));
int esAceptada(const char *palabra);
void validar_palabra(const char *palabra);

#endif