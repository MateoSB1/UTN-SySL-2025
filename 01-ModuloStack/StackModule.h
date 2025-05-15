#ifndef STACKMODULE_H
#define STACKMODULE_H

#include <stdbool.h>

typedef struct StackModule StackModule;

StackModule* initialize();
void push(StackModule *stack, int value);
int pop(StackModule *stack);
bool isEmpty(StackModule *stack);
bool isFull(StackModule *stack);
void freeStack(StackModule *stack); // para liberar la estructura dinámica correctamente

#endif //STACKMODULE_H
