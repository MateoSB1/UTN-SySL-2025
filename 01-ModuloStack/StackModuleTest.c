#include "StackModule.h"
#include <stdio.h>
#include <assert.h>
#include <time.h>

#define TEST_STACK_CAPACITY 100
#define TEST_STACK_CAPACITY 10000000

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
        printf("Esto indica que la estructura probablemente es dinamica y no tiene tope.\n");
        // Vaciamos y salimos del test
        while (!isEmpty(stack)) {
            pop(stack);
        }
    }
    // Si se llenó, seguimos con los tests normales
    else {
        assert(isFull(stack));

        pop(stack);
        assert(!isFull(stack));

        while (!isEmpty(stack)) {
            pop(stack);
        }
    }
}

void testPopOnEmpty(StackModule* stack) {
    printf("Test: pop on empty stack (debe imprimir error)\n");
    assert(isEmpty(stack));
    int result = pop(stack); // Se espera que devuelva -1 en estática o aborte en dinámica
    (void)result; // silencia warning si no se usa
}

void testBenchmarkPush(StackModule* stack) {
    printf("Test: Benchmark Push\n");

    clock_t inicio = clock();

    for (int i = 0; i < TEST_STACK_CAPACITY; ++i) {

        push(stack, i);
    }

    clock_t fin = clock();
    double tiempo = (double)(fin - inicio) / CLOCKS_PER_SEC;
    printf("Tiempo de push: %.6f segundos\n", tiempo);
}

void testBenchmarkPop(StackModule* stack) {
    printf("Test: Benchmark Pop\n");
    
    clock_t inicio = clock();

    for (int i = TEST_STACK_CAPACITY - 1; i >= 0; --i) {
        if (pop(stack) != i) {
            printf("Error: pop did not return expected value %d\n", i);
        }
    }

    clock_t fin = clock();
    double tiempo = (double)(fin - inicio) / CLOCKS_PER_SEC;
    printf("Tiempo de pop: %.6f segundos\n", tiempo);
}

int main() {
    printf("Inicializando stack...\n");
    StackModule* stack = initialize();

    testPushAndPop(stack);
    testIsEmpty(stack);
    testIsFull(stack);
    testPopOnEmpty(stack);

    testBenchmarkPush(stack);
    testBenchmarkPop(stack);

    freeStack(stack);

    printf("Todos los tests pasaron correctamente.\n");
    return 0;
}
