#ifndef STACKMODULE_H
#define STACKMODULE_H

#include <stdbool.h>

typedef struct StackModule StackModule;

void push(StackModule *stack, int value);
void pop(StackModule *stack);
bool isEmpty(StackModule *stack);
bool isFull(StackModule *stack);

#endif //STACKMODULE_H
