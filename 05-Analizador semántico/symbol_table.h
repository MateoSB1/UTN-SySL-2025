#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#define MAX_SYMBOLS 1000

/* Tipo de símbolo: variable o función */
typedef enum {
    SYM_VAR,
    SYM_FUNC
} SymbolKind;

/* Entrada individual en la tabla de símbolos */
typedef struct {
    char *name;
    char *type;      // tipo de dato (ej: int, char, float)
    SymbolKind kind; // SYM_VAR o SYM_FUNC
} Symbol;

/* Tabla de símbolos */
typedef struct {
    Symbol symbols[MAX_SYMBOLS];
    int count;
} SymbolTable;

/* Funciones básicas */
void init_symbol_table(SymbolTable *table);
int is_declared(SymbolTable *table, const char *name);
void add_symbol(SymbolTable *table, const char *name, const char *type, SymbolKind kind);
const char* get_symbol_type(SymbolTable *table, const char *name);
SymbolKind get_symbol_kind(SymbolTable *table, const char *name);
void print_symbol_table(SymbolTable *table);

#endif /* SYMBOL_TABLE_H */
