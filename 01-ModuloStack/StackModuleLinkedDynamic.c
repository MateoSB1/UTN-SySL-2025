#include "StackModule.h"
#include <stdlib.h>
#include <stdio.h>

typedef struct StackNode {
    int data;
    struct StackNode *next;
} StackNode;

struct StackModule {
    StackNode *top;
};


StackModule* initialize(){
    StackModule *stack = malloc(sizeof(*stack));
    stack->top = NULL;
    return stack;
}

void push(StackModule *stack, int value){
    StackNode *newNode = malloc(sizeof(*newNode));
    newNode->data = value;
    newNode->next = stack->top;
    stack->top = newNode;
}

int pop(StackModule *stack){
    if(isEmpty(stack)){
        fprintf(stderr, "Error: Pop from empty stack\n");
        exit(EXIT_FAILURE);
    }

    StackNode *aux = stack->top;
    int value = aux->data;
    stack->top = aux->next;
    free(aux);
    return value;
}

bool isEmpty(StackModule *stack){
    return stack->top == NULL;
}

bool isFull(StackModule* stack) {
    printf("Aviso: isFull() llamado en una estructura dinamica. Siempre devuelve false (no aplica).\n");
    return false;   // al ser un stack dinámico realmente nunca se llenaría, a menos que se agote la memoria
}

void freeStack(StackModule *stack) {
    while (!isEmpty(stack)) {
        pop(stack);
    }
    free(stack);
}