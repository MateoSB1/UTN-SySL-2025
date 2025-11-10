#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#define MAX_SYMBOLS 1000
#define MAX_PARAMS 10

/* Tipo de símbolo: variable o función */
typedef enum {
    SYM_VAR,
    SYM_FUNC
} SymbolKind;

/* Información de parámetros de función */
typedef struct {
    char *type;
    char *name;
} ParamInfo;

/* Entrada individual en la tabla de símbolos */
typedef struct {
    char *name;
    char *type;           // tipo de dato (ej: int, char, float)
    SymbolKind kind;      // SYM_VAR o SYM_FUNC
    int param_count;      // cantidad de parámetros
    ParamInfo params[MAX_PARAMS];  // información de parámetros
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
void add_function_with_params(SymbolTable *table, const char *name, const char *return_type, ParamInfo *params, int param_count);
const char* get_symbol_type(SymbolTable *table, const char *name);
SymbolKind get_symbol_kind(SymbolTable *table, const char *name);
Symbol* get_symbol(SymbolTable *table, const char *name);
void print_symbol_table(SymbolTable *table);

/* Verificación de tipos */
int are_types_compatible(const char *type1, const char *type2);
const char* get_operation_result_type(const char *type1, const char *type2, const char *op);

#endif