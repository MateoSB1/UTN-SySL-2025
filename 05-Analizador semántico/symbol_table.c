#include <string.h>
#include <stdlib.h>
#include "symbol_table.h"

/* Inicializar tabla de símbolos */
void init_symbol_table(SymbolTable *table)
{
    table->count = 0;
}

/* Verificar si un nombre ya está declarado */
int is_declared(SymbolTable *table, const char *name)
{
    for (int i = 0; i < table->count; i++)
    {
        if (strcmp(table->names[i], name) == 0)
        {
            return 1; // Ya existe
        }
    }
    return 0; // No existe
}

/* Agregar un nombre a la tabla */
void add_symbol_name(SymbolTable *table, const char *name)
{
    if (table->count < MAX_SYMBOLS)
    {
        table->names[table->count] = strdup(name);
        table->count++;
    }
}
