#ifndef STACKMODULE_H
#define STACKMODULE_H

#include <stdbool.h>

/**
 * @file StackModule.h
 * @brief Interfaz para la implementación de una pila (Stack).
 *
 * Define las operaciones básicas para trabajar con una pila, incluyendo inicialización,
 * inserción, extracción, verificación de estado y liberación de memoria.
 */

/**
 * @typedef StackModule
 * @brief Representa la pila. Su implementación es opaca y depende de la implementación interna.
 */
typedef struct StackModule StackModule;


/**
 * @typedef StackItem
 * @brief Definición del tipo de dato para elementos del stack:
 */
typedef int StackItem;

/**
 * @brief Inicializa una nueva pila.
 * 
 * @pre Ninguna.
 * @post Devuelve un puntero a un StackModule válido con la pila vacía.
 * 
 * @return StackModule* Puntero a la nueva pila inicializada.
 */
StackModule* initialize();

/**
 * @brief Inserta un valor en la cima de la pila.
 * 
 * @pre `stack` debe ser un puntero válido a un StackModule previamente inicializado.
 * @pre La pila no debe estar llena (`isFull(stack)` debe ser `false`).
 * @post El valor `value` será el nuevo elemento en la cima de la pila.
 * 
 * @param stack Puntero a la pila.
 * @param value Valor a insertar en la pila.
 */
void push(StackModule *stack, int value);

/**
 * @brief Extrae y devuelve el valor en la cima de la pila.
 * 
 * @pre `stack` debe ser un puntero válido a un StackModule previamente inicializado.
 * @pre La pila no debe estar vacía (`isEmpty(stack)` debe ser `false`).
 * @post El valor en la cima de la pila será eliminado, y el siguiente elemento (si existe)
 *       será la nueva cima de la pila.
 * 
 * @param stack Puntero a la pila.
 * @return int Valor que estaba en la cima de la pila.
 */
StackItem pop(StackModule *stack);

/**
 * @brief Verifica si la pila está vacía.
 * 
 * @pre `stack` debe ser un puntero válido a un StackModule previamente inicializado.
 * @post Ninguna.
 * 
 * @param stack Puntero a la pila.
 * @return true Si la pila está vacía.
 * @return false Si la pila no está vacía.
 */
bool isEmpty(StackModule *stack);

/**
 * @brief Verifica si la pila está llena.
 * 
 * @pre `stack` debe ser un puntero válido a un StackModule previamente inicializado.
 * @post Ninguna.
 * 
 * @param stack Puntero a la pila.
 * @return true Si la pila está llena.
 * @return false Si la pila no está llena.
 */
bool isFull(StackModule *stack);

/**
 * @brief Libera toda la memoria asociada con la pila.
 * 
 * @pre `stack` debe ser un puntero válido a un StackModule previamente inicializado.
 * @post Toda la memoria dinámica asociada con la pila será liberada.
 * 
 * @param stack Puntero a la pila.
 */
void freeStack(StackModule *stack);

#endif //STACKMODULE_H