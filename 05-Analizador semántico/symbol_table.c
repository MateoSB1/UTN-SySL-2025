#include <string.h>
#include <stdlib.h>
#include <stdio.h>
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
        if (strcmp(table->symbols[i].name, name) == 0)
        {
            return 1; // Ya existe
        }
    }
    return 0; // No existe
}

/* Agregar un símbolo (variable o función) */
void add_symbol(SymbolTable *table, const char *name, const char *type, SymbolKind kind)
{
    if (table->count < MAX_SYMBOLS)
    {
        table->symbols[table->count].name = strdup(name);
        table->symbols[table->count].type = strdup(type);
        table->symbols[table->count].kind = kind;
        table->count++;
    }
}

/* Obtener tipo de un símbolo */
const char* get_symbol_type(SymbolTable *table, const char *name)
{
    for (int i = 0; i < table->count; i++)
    {
        if (strcmp(table->symbols[i].name, name) == 0)
        {
            return table->symbols[i].type;
        }
    }
    return NULL; // No encontrado
}

/* Obtener tipo de símbolo (variable o función) */
SymbolKind get_symbol_kind(SymbolTable *table, const char *name)
{
    for (int i = 0; i < table->count; i++)
    {
        if (strcmp(table->symbols[i].name, name) == 0)
        {
            return table->symbols[i].kind;
        }
    }
    return SYM_VAR; // Por defecto
}

/* Mostrar contenido de la tabla (para depuración o informe) */
void print_symbol_table(SymbolTable *table)
{
    printf("\n--- Tabla de símbolos ---\n");
    for (int i = 0; i < table->count; i++)
    {
        const char *tipoSimbolo = (table->symbols[i].kind == SYM_FUNC) ? "función" : "variable";
        printf("  %-15s | %-8s | %s\n", table->symbols[i].name, table->symbols[i].type, tipoSimbolo);
    }
    printf("--------------------------\n");
}