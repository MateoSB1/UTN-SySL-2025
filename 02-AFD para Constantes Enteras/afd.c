#include <ctype.h>
#include "afd.h"

typedef enum {
    SYM_0,
    SYM_1_7,
    SYM_8_9,
    SYM_Xx,
    SYM_HEX,
    SYM_OTHER,
    SYM_COUNT
} Simbolo;

static Simbolo clasificar(char c) {
    if (c == '0') return SYM_0;
    if (c >= '1' && c <= '7') return SYM_1_7;
    if (c == '8' || c == '9') return SYM_8_9;
    if (c == 'x' || c == 'X') return SYM_Xx;
    if ((c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')) return SYM_HEX;
    return SYM_OTHER;
}

static const Estado delta[Q_COUNT][SYM_COUNT] = {
    {  Q2,    Q1,     Q1,     Q6,     Q6,     Q6 },
    {  Q1,    Q1,     Q1,     Q6,     Q6,     Q6 },
    {  Q3,    Q3,     Q6,     Q4,     Q6,     Q6 },
    {  Q3,    Q3,     Q6,     Q6,     Q6,     Q6 },
    {  Q5,    Q5,     Q5,     Q6,     Q5,     Q6 },
    {  Q5,    Q5,     Q5,     Q6,     Q5,     Q6 },
    {  Q6,    Q6,     Q6,     Q6,     Q6,     Q6 }
};

static bool es_aceptacion(Estado q) {
    // Acepta: Q1 (decimal), Q2 ("0"), Q3 (octal), Q5 (hex)
    return (q == Q1 || q == Q2 || q == Q3 || q == Q5);
}

// bool afd_es_constante_entera(const char *lexema) {
//     Estado q = Q0;
//     for (const char *p = lexema; *p; ++p) {
//         Simbolo a = clasificar(*p);
//         q = delta[q][a];
//         if (q == Q6) break; // rechazo
//     }
//     return es_aceptacion(q);
// }

Categoria afd_categoria(const char *lexema) {
    Estado q = Q0;
    for (const char *p = lexema; *p; ++p) {
        Simbolo a = clasificar(*p);
        q = delta[q][a];
        if (q == Q6) return CONST_INVALIDA;
    }

    switch (q) {
        case Q1: return CONST_DECIMAL;
        case Q2: return CONST_CERO;
        case Q3: return CONST_OCTAL;
        case Q5: return CONST_HEXA;
        default: return CONST_INVALIDA;
    }
}