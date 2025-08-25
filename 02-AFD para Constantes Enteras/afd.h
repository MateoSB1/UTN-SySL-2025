#ifndef AFD_H
#define AFD_H

#include <stdbool.h>

typedef enum {
    CONST_INVALIDA,
    CONST_DECIMAL,
    CONST_OCTAL,
    CONST_HEXA,
    CONST_CERO
} Categoria;

typedef enum { Q0, Q1, Q2, Q3, Q4, Q5, Q6, Q_COUNT } Estado;

//bool afd_es_constante_entera(const char *lexema);
Categoria afd_categoria(const char *palabra);

#endif
