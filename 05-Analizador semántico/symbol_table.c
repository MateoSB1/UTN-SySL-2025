#include <string.h>
#include <stdlib.h>
#include <stdio.h>
#include "symbol_table.h"

/* Inicializar tabla de símbolos */
void init_symbol_table(SymbolTable *table)
{
    table->count = 0;
    table->current_scope = 0;
}

/* Liberar toda la memoria de la tabla de símbolos */
void cleanup_symbol_table(SymbolTable *table)
{
    for (int i = 0; i < table->count; i++)
    {
        free(table->symbols[i].name);
        free(table->symbols[i].type);
        for (int j = 0; j < table->symbols[i].param_count; j++)
        {
            free(table->symbols[i].params[j].type);
            free(table->symbols[i].params[j].name);
        }
    }
    table->count = 0;
    table->current_scope = 0;
}

/* Entrar a un nuevo scope */
void enter_scope(SymbolTable *table)
{
    table->current_scope++;
}

/* Salir del scope actual (eliminar símbolos del scope) */
void exit_scope(SymbolTable *table)
{
    if (table->current_scope > 0)
    {
        // Eliminar símbolos del scope actual
        int i = 0;
        while (i < table->count)
        {
            if (table->symbols[i].scope_level == table->current_scope)
            {
                // Liberar memoria
                free(table->symbols[i].name);
                free(table->symbols[i].type);
                for (int j = 0; j < table->symbols[i].param_count; j++)
                {
                    free(table->symbols[i].params[j].type);
                    free(table->symbols[i].params[j].name);
                }

                // Mover todos los símbolos posteriores una posición atrás
                for (int j = i; j < table->count - 1; j++)
                {
                    table->symbols[j] = table->symbols[j + 1];
                }
                table->count--;
            }
            else
            {
                i++;
            }
        }
        table->current_scope--;
    }
}

/* Verificar si un nombre ya está declarado en cualquier scope visible */
int is_declared(SymbolTable *table, const char *name)
{
    // Buscar desde el scope más interno hacia afuera
    for (int i = table->count - 1; i >= 0; i--)
    {
        if (strcmp(table->symbols[i].name, name) == 0 &&
            table->symbols[i].scope_level <= table->current_scope)
        {
            return 1;
        }
    }
    return 0;
}

/* Verificar si una función con la misma firma ya existe */
int is_function_signature_declared(SymbolTable *table, const char *name, ParamInfo *params, int param_count)
{
    for (int i = 0; i < table->count; i++)
    {
        if (strcmp(table->symbols[i].name, name) == 0 &&
            table->symbols[i].kind == SYM_FUNC)
        {
            // Mismo nombre de función encontrado
            // Verificar si la firma es idéntica
            if (table->symbols[i].param_count == param_count)
            {
                int same_signature = 1;
                for (int j = 0; j < param_count; j++)
                {
                    if (strcmp(table->symbols[i].params[j].type, params[j].type) != 0)
                    {
                        same_signature = 0;
                        break;
                    }
                }
                if (same_signature)
                {
                    return 1; // Firma idéntica encontrada
                }
            }
        }
    }
    return 0; // No hay función con la misma firma
}

/* Verificar si un nombre ya está declarado en el scope actual */
int is_declared_in_current_scope(SymbolTable *table, const char *name)
{
    for (int i = 0; i < table->count; i++)
    {
        if (strcmp(table->symbols[i].name, name) == 0 &&
            table->symbols[i].scope_level == table->current_scope)
        {
            return 1;
        }
    }
    return 0;
}

/* Agregar un símbolo (variable o función simple) */
void add_symbol(SymbolTable *table, const char *name, const char *type, SymbolKind kind)
{
    if (table->count < MAX_SYMBOLS)
    {
        table->symbols[table->count].name = strdup(name);
        table->symbols[table->count].type = strdup(type);
        table->symbols[table->count].kind = kind;
        table->symbols[table->count].scope_level = table->current_scope;
        table->symbols[table->count].param_count = 0;
        table->count++;
    }
}

/* Agregar función con información de parámetros */
void add_function_with_params(SymbolTable *table, const char *name, const char *return_type, ParamInfo *params, int param_count)
{
    if (table->count < MAX_SYMBOLS)
    {
        table->symbols[table->count].name = strdup(name);
        table->symbols[table->count].type = strdup(return_type);
        table->symbols[table->count].kind = SYM_FUNC;
        table->symbols[table->count].scope_level = table->current_scope;
        table->symbols[table->count].param_count = param_count;

        for (int i = 0; i < param_count && i < MAX_PARAMS; i++)
        {
            table->symbols[table->count].params[i].type = strdup(params[i].type);
            table->symbols[table->count].params[i].name = strdup(params[i].name);
        }

        table->count++;
    }
}

/* Obtener tipo de un símbolo (busca desde scope interno hacia afuera) */
const char *get_symbol_type(SymbolTable *table, const char *name)
{
    for (int i = table->count - 1; i >= 0; i--)
    {
        if (strcmp(table->symbols[i].name, name) == 0 &&
            table->symbols[i].scope_level <= table->current_scope)
        {
            return table->symbols[i].type;
        }
    }
    return NULL;
}

/* Obtener tipo de símbolo (variable o función) */
SymbolKind get_symbol_kind(SymbolTable *table, const char *name)
{
    for (int i = table->count - 1; i >= 0; i--)
    {
        if (strcmp(table->symbols[i].name, name) == 0 &&
            table->symbols[i].scope_level <= table->current_scope)
        {
            return table->symbols[i].kind;
        }
    }
    return SYM_VAR;
}

/* Obtener símbolo completo */
Symbol *get_symbol(SymbolTable *table, const char *name)
{
    for (int i = table->count - 1; i >= 0; i--)
    {
        if (strcmp(table->symbols[i].name, name) == 0 &&
            table->symbols[i].scope_level <= table->current_scope)
        {
            return &table->symbols[i];
        }
    }
    return NULL;
}

/* Verificar compatibilidad de tipos */
int are_types_compatible(const char *type1, const char *type2)
{
    if (type1 == NULL || type2 == NULL)
        return 0;

    if (strcmp(type1, type2) == 0)
        return 1;

    // int ↔ char (compatibles)
    if ((strcmp(type1, "int") == 0 && strcmp(type2, "char") == 0) ||
        (strcmp(type1, "char") == 0 && strcmp(type2, "int") == 0))
        return 1;

    // float ↔ double (compatibles)
    if ((strcmp(type1, "float") == 0 && strcmp(type2, "double") == 0) ||
        (strcmp(type1, "double") == 0 && strcmp(type2, "float") == 0))
        return 1;

    // int/char → float/double (promoción implícita permitida)
    if ((strcmp(type1, "float") == 0 || strcmp(type1, "double") == 0) &&
        (strcmp(type2, "int") == 0 || strcmp(type2, "char") == 0))
        return 1;

    return 0;
}

/* Obtener tipo resultado de una operación */
const char *get_operation_result_type(const char *type1, const char *type2, const char *op)
{
    if (type1 == NULL || type2 == NULL)
        return "int";

    if (strcmp(op, "<") == 0 || strcmp(op, ">") == 0 ||
        strcmp(op, "<=") == 0 || strcmp(op, ">=") == 0 ||
        strcmp(op, "==") == 0 || strcmp(op, "!=") == 0 ||
        strcmp(op, "&&") == 0 || strcmp(op, "||") == 0)
        return "int";

    if (strcmp(type1, "double") == 0 || strcmp(type2, "double") == 0)
        return "double";

    if (strcmp(type1, "float") == 0 || strcmp(type2, "float") == 0)
        return "float";

    if (strcmp(type1, "long") == 0 || strcmp(type2, "long") == 0)
        return "long";

    return "int";
}

/* Mostrar contenido de la tabla */
void print_symbol_table(SymbolTable *table)
{
    printf("\n--- Tabla de símbolos ---\n");
    if (table->count == 0)
    {
        printf("    (vacía).\n");
    }
    else
    {
        for (int i = 0; i < table->count; i++)
        {
            if (table->symbols[i].kind == SYM_FUNC)
            {
                printf(" FUNCIÓN: %-20s | Retorna: %-12s | Scope: %d\n",
                       table->symbols[i].name, table->symbols[i].type, table->symbols[i].scope_level);
                if (table->symbols[i].param_count > 0)
                {
                    printf("• Parámetros: \n");
                    for (int j = 0; j < table->symbols[i].param_count; j++)
                    {
                        printf("    - %-10s | %-10s \n",
                               table->symbols[i].params[j].type,
                               table->symbols[i].params[j].name);
                    }
                }
                else
                {
                    printf("    (sin parámetros). \n");
                }
            }
            else
            {
                printf(" VARIABLE: %-20s | Tipo: %-12s | Scope: %d\n",
                       table->symbols[i].name, table->symbols[i].type, table->symbols[i].scope_level);
            }
        }
    }

    printf("--------------------------\n");
}