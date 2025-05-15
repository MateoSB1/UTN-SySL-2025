#include <stdio.h>
#include <assert.h>
#include "StackModule.h"

#define TEST_STACK_CAPACITY 100

void testPushAndPop(StackModule* stack) {
    printf("Test: push and pop\n");
    push(stack, 10);
    push(stack, 20);
    push(stack, 30);
    assert(!isEmpty(stack));
    assert(pop(stack) == 30);
    assert(pop(stack) == 20);
    assert(pop(stack) == 10);
    assert(isEmpty(stack));
}

void testIsEmptyAndIsFull(StackModule* stack) {
    printf("Test: isEmpty and isFull\n");

    assert(isEmpty(stack));
    for (int i = 0; i < TEST_STACK_CAPACITY; ++i) {
        push(stack, i);
    }
    assert(isFull(stack));
    for (int i = 0; i < TEST_STACK_CAPACITY; ++i) {
        pop(stack);
    }
    assert(isEmpty(stack));
}

void testPopOnEmpty(StackModule* stack) {
    printf("Test: pop on empty stack (debe imprimir error)\n");
    assert(isEmpty(stack));
    int result = pop(stack); // Se espera que devuelva -1 en estática o aborte en dinámica
    (void)result; // silencia warning si no se usa
}

void runAllTests() {
    printf("Inicializando stack...\n");
    StackModule* stack = initialize();

    testPushAndPop(stack);
    testIsEmptyAndIsFull(stack);
    testPopOnEmpty(stack);

    freeStack(stack);

    printf("Todos los tests pasaron correctamente.\n");
}

int main() {
    runAllTests();
    return 0;
}
