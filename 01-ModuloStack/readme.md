# Trabajo Práctico 01 - Módulo Stack

## Equipo 06
Curso: K2151  
Año de cursada: 2025

---

## Autores de la resolución

- Brancato, Mateo Salvador
    - **GitHub:** [MateooSB](https://github.com/MateooSB)
    - **Legajo:** _[215.121-2]_
- Cuccioletti Vega, Fernando Martin
    - **GitHub:** [fcucciolettivega](https://github.com/fcucciolettivega)
    - **Legajo:** _[172.697-3]_
- Marzetti, Andrea Noemi
    - **GitHub:** [andreamarzetti](https://github.com/andreamarzetti)
    - **Legajo:** _[178.016-5]_
- Rodriguez, Pablo Nicolas
  - **GitHub:** [pablo-utn](https://github.com/pablo-utn)  
  - **Legajo:** _[126.928-8]_  
- Scatolon, Nicolas Martin
    - **GitHub:** [nicoScatolon](https://github.com/nicoScatolon)
    - **Legajo:** _[214.125-5]_
- Zarate, Juan Cruz
    - **GitHub:** [Juanter134](https://github.com/Juanter134)
    - **Legajo:** _[214.254-5]_

---

## Enunciado

### Objetivos

Construir dos implementaciones del Módulo Stack de `int`s.

### Temas

- Módulos
- Interfaz
- Stack
- Unit tests
- `assert`
- Reserva estática de memoria
- Ocultamiento de información
- Encapsulamiento
- Precondiciones y poscondiciones
- Call stack y heap
- Reserva dinámica de memoria
- Punteros
- `malloc`, `free`

### Tareas

1. Analizar el stack de la sección 4.3 de [KR1988]. 
2. Codificar la interfaz `StackModule.h` con las operaciones: Push, Pop, IsEmpty, IsFull. 
3. Documentar `StackModule.h` con pre y poscondiciones. 
4. Codificar los unit tests en `StackModuleTest.c`. 
5. Implementar una versión contigua y estática en `StackModuleContiguousStatic.c`. 
6. Probarla con `StackModuleTest.c`.
7. Implementar una versión enlazada y dinámica en `StackModuleLinkedDynamic.c`. 
8. Probarla con `StackModuleTest.c`.  
9. Construir un benchmark comparativo de tiempos de ejecución. 
10. Diseñar un Makefile para compilar ambas implementaciones y correr tests.  
11. Responder las siguientes preguntas:
- ¿Cuál es la mejor implementación? Justifique.
- ¿Qué cambios haría para evitar precondiciones? ¿Qué implicancia tiene?
- ¿Cómo haría para que el stack sea genérico (no solo de `int`)?
- ¿Cómo rediseñaría el módulo para permitir múltiples stacks?

### Restricciones

- En `StackModule.h`:
    - Aplicar guardas de inclusión.
    - Declarar `typedef int StackItem;`

- En `StackModuleTest.c`:
    - Incluir `assert.h` y utilizar `assert`.

- En ambas implementaciones:
    - Usar `static` para encapsulamiento.

- Implementación contigua y estática:
    - No usar índices, sí aritmética de punteros.
    - Aplicar idiom para stacks.

- Implementación enlazada y dinámica:
    - Usar `malloc` y `free`.
    - No usar `sizeof(tipo)`, solo `sizeof(expresion)`.

---

## Hipótesis de trabajo
Definir una interfaz para dos implementaciones distintas permite aplicar el concepto de polimorfismo, lo que posibilita utilizar ambas implementaciones de forma intercambiable, a pesar de que cada una tenga un desarrollo interno diferente. 

Por otro lado, realizar operaciones sobre vectores (estructuras contiguas y de tamaño fijo) ofrece menor flexibilidad que una implementación dinámica y enlazada, pero brinda una mayor velocidad de acceso. Esto se debe a que los vectores, al tener un espacio de memoria contiguo y conocido, permiten acceder rápidamente a cualquier posición. En cambio, en las estructuras dinámicas y enlazadas, cada nodo solo conoce la dirección del siguiente, lo que implica recorrer la estructura secuencialmente y hace más lenta y pesada operación.

---

## Contenido de la carpeta

- `readme.md`: integrantes y consigna.
- `StackModule.h`: interfaz común.
- `StackModuleTest.c`: archivo de pruebas.
- `StackModuleContiguousStatic.c`: implementación contigua/estática.
- `StackModuleLinkedDynamic.c`: implementación enlazada/dinámica.
- `Makefile`: para compilar y correr tests.
- `resolucion.md`: respuestas a las consignas del punto 12 y tabla comparativa de tiempos.

---
# Tareas

## Benchmark comparativo de tiempos de ejecución 
En 10.000.000 ejecuciones:

| Implementación           | Push (segundos) | Pop (segundos) |
|--------------------------|--------|--------|
| Contiguous Static Stack  |0.043000|0.036000|
| Linked Dynamic Stack     |0.569000|0.469000|

## Preguntas
### ¿Cuál es la mejor implementación? Justifique.
#### 💡 Contigua y Estática: Se recomienda la implementación si el objetivo es una solución simple, rápida y con límites bien definidos:

- Es ideal para sistemas embebidos o de tiempo real donde se conoce el tamaño máximo del stack.
- No necesita gestión dinámica de memoria, lo que reduce errores y simplifica el mantenimiento.

#### 💡 Enlazada y Dinámica: Se recomienda la implementación si el objetivo es una solución flexible, escalable y reutilizable:

- Permite múltiples pilas coexistiendo sin interferencia.
- Se adapta a contextos donde no se conoce la cantidad de elementos a manejar previamente.
- Es más adecuada para aplicaciones reales complejas.

---

**La mejor implementación es la enlazada y dinámica** porque permite mayor flexibilidad, múltiples instancias de pila, y escalabilidad sin límites rígidos de capacidad.
> Aunque con mayor complejidad técnica, es la solución más robusta y reutilizable en proyectos medianos o grandes. Por el contrario, la versión estática es más adecuada para casos de uso simples o ambientes con restricciones de memoria estrictas.



### ¿Qué cambios haría para evitar precondiciones? ¿Qué implicancia tiene?
Modificaría funciones como pop() para que devuelvan un estado de éxito (booleano), obteniendo el valor a recuperar mediante un parámetro auxiliar pasado por referencia, en lugar de asumir condiciones previas (como que el stack no esté vacío). De esta manera se mejora la robustez, usabilidad y seguridad del módulo, permitiendo que los errores se manejen de forma controlada en vez de abortar el programa. Esto aumenta la confiabilidad general, especialmente en sistemas más grandes o reutilizables.

### ¿Cómo haría para que el stack sea genérico (no solo de `int`)?
La implementación de un stack generico se puede realizar a través del uso de macros (#define) en los archivos de C de cada variante de los stacks. Esto se debe a que cada vez que se utiliza un macro, el compliador reemplaza la palabra definida y la reemplaza por la lógica dentro del lo escrito en el define.

### ¿Cómo rediseñaría el módulo para permitir múltiples stacks?
Para permitir múltiples stacks, el módulo debe evitar el uso de variables `static` compartidas. En lugar de retornar una instancia fija, `initialize()` debe devolver un puntero a una nueva estructura `StackModule` reservada con `malloc`. Cada stack tendrá su propio bloque de memoria y datos independientes, incluso en la versión estática (manteniendo un array interno). Así se habilita la coexistencia de múltiples pilas sin interferencias, mejorando la reutilización y escalabilidad del módulo.


## Conclusión:
Este trabajo permitió implementar y comparar dos versiones del módulo Stack: una contigua y estática, y otra enlazada y dinámica. Se aplicaron conceptos clave como encapsulamiento, uso de punteros, memoria dinámica y pruebas unitarias. A través del benchmark, se evaluó el rendimiento de cada enfoque. Se diseñó una interfaz común, se resolvieron casos límite y se reflexionó sobre extensibilidad, como hacer el stack genérico o permitir múltiples instancias. El proyecto integró teoría y práctica, consolidando habilidades en programación en C.
