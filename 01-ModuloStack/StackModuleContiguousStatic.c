#include "StackModule.h"
#include <stdio.h>

#define STACK_SIZE 10000000

struct StackModule {
    int *base;     // puntero al inicio del array
    int *top;      // puntero al tope actual
    int *end;      // puntero al final (base + tamaño)
    int data[STACK_SIZE];  // almacenamiento
};

StackModule* initialize() {
    static StackModule stack; // Memoria estática
    stack.base = stack.data;
    stack.top = stack.data;
    stack.end = stack.data + STACK_SIZE;
    return &stack;
}

void push(StackModule *stack, int value) {
    if (!isFull(stack)) {
        *(stack->top) = value;
        stack->top++;
    } else {
        fprintf(stderr, "Error: Stack lleno\n");
    }
}

int pop(StackModule *stack) {
    if (!isEmpty(stack)) {
        stack->top--;
        return *(stack->top);
    } else {
        fprintf(stderr, "Error: Pop de stack vacio\n");
        return -1; // Valor especial para indicar error
    }
}

bool isEmpty(StackModule *stack) {
    return stack->top == stack->base;
}

bool isFull(StackModule *stack) {
    return stack->top == stack->end;
}

void freeStack(StackModule *stack){}