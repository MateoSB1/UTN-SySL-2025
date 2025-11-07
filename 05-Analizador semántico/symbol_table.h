#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#define MAX_SYMBOLS 1000

/* Tabla de símbolos simple */
typedef struct
{
    char *names[MAX_SYMBOLS]; // Solo guardamos nombres de variables
    int count;                // Cantidad de variables guardadas
} SymbolTable;

/* Funciones básicas */
void init_symbol_table(SymbolTable *table);
int is_declared(SymbolTable *table, const char *name);
void add_symbol_name(SymbolTable *table, const char *name);

#endif /* SYMBOL_TABLE_H */
