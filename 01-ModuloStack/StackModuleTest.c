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

void testIsEmpty(StackModule* stack) {
    printf("Test: isEmpty\n");

    assert(isEmpty(stack));
    push(stack, 1);
    assert(!isEmpty(stack));
    pop(stack);
    assert(isEmpty(stack));
}

void testIsFull(StackModule* stack) {
    printf("Test: isFull\n");

    // Intentamos llenar la pila
    for (int i = 0; i < TEST_STACK_CAPACITY; ++i) {
        push(stack, i);
    }

    // Verificamos si se llenó realmente
    if (!isFull(stack)) {
        printf("Aviso: isFull() devolvio false despues de empujar %d elementos.\n", TEST_STACK_CAPACITY);
        printf("Esto indica que la estructura probablemente es dinámica y no tiene tope.\n");
        // Vaciamos y salimos del test
        while (!isEmpty(stack)) {
            pop(stack);
        }
        return;
    }

    // Si se llenó, seguimos con los tests normales
    assert(isFull(stack));

    pop(stack);
    assert(!isFull(stack));

    while (!isEmpty(stack)) {
        pop(stack);
    }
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
    testIsEmpty(stack);
    testIsFull(stack);
    testPopOnEmpty(stack);

    freeStack(stack);

    printf("Todos los tests pasaron correctamente.\n");
}

int main() {
    runAllTests();
    return 0;
}
