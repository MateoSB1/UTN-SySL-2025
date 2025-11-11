# Trabajo Práctico 05 - Analizador Semántico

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

Haciendo uso de Flex y Bison, implementar en C un programa que realice el análisis léxico, sintáctico y semántico de un archivo fuente del lenguaje C generando su respectivo reporte sobre el análisis realizado.

### Validaciones semánticas requeridas:

- **Control de doble declaración de variables** (se consideran que todas las variables están en el mismo ámbito para simplificar la validación) → Utilizar Tabla de Símbolos
- **Control de cantidad y tipos de parámetros en la invocación a funciones** → Utilizar Tabla de Símbolos
- **Al menos un control de tipos de datos** (ej: asignación de un valor a una variable)

### Objetivos del TP #5:

- Agregar la tabla de símbolos y todas las validaciones semánticas pedidas a lo ya construido en el TP #4
- Realizar los archivos de prueba para el análisis semántico y su informe en el README

---

## Descripción de la solución

El proyecto extiende el analizador sintáctico del TP #4 agregando capacidades de análisis semántico mediante una tabla de símbolos.

**Componentes principales:**
- `scanner.l`: Analizador léxico (heredado del TP #4)
- `parser.y`: Analizador sintáctico con validaciones semánticas integradas
- `symbol_table.h`: Definición de la estructura de tabla de símbolos
- `symbol_table.c`: Implementación de la tabla de símbolos
- `Makefile`: Sistema de build que compila e integra todos los componentes

**Validaciones semánticas implementadas:**
- ✅ Detección de doble declaración de variables

---

## Contenido de la carpeta

```
05-Analizador semántico/
├── scanner.l              # Analizador léxico (Flex)
├── parser.y               # Analizador sintáctico y semántico (Bison)
├── symbol_table.h         # Tabla de símbolos (interfaz)
├── symbol_table.c         # Tabla de símbolos (implementación)
├── Makefile               # Construcción del proyecto
├── README.md              # Este archivo
└── pruebas/               # Casos de prueba
    ├── prueba-01-valido.c
    ├── prueba-02-error-doble-declaracion.c
    ├── prueba-03-error-funcion-repetida.c
    ├── prueba-04-error-asignacion-incompatible.c
    ├── prueba-05-valido-completo.c
    ├── prueba-06-error-llamada-funcion.c
    ├── prueba-07-error-modulo-flotante.c
    ├── prueba-08-error-variable-no-declarada.c
    └── prueba-09-error-funcion-no-declarada.c
```

---

## Compilación

### Requisitos previos
- GCC (compilador de C)
- Flex (generador de analizadores léxicos)
- Bison (generador de analizadores sintácticos)

### Comandos de compilación

**Compilar el analizador:**
```bash
make
```

**Limpiar archivos generados:**
```bash
make clean
```

**Ejecutar todas las pruebas:**
```bash
make test
```

---

## Uso

### Ejecutar el analizador con un archivo:

```bash
./analizador <archivo.c>
```

**Ejemplo:**
```bash
./analizador pruebas/prueba-01-valido.c
```

### Salida esperada

El analizador imprime:
1. **Información de declaraciones** detectadas durante el análisis
2. **Errores sintácticos** (si los hay)
3. **Errores semánticos** (si los hay)
4. **Tabla de símbolos** al final del análisis
5. **Resumen del resultado** (exitoso o fallido)

---

## Casos de Prueba

### ✅ Prueba 01: Programa válido básico
**Archivo:** `prueba-01-valido.c`

**Descripción:** Programa simple con declaraciones de variables, funciones y uso correcto de tipos.

**Contenido:**
```c
int x;
float y;

int suma(int a, int b) {
    int resultado;
    resultado = a + b;
    return resultado;
}

float multiplicar(float a, float b) {
    return a * b;
}

int main() {
    int z;
    float w;

    x = 10;
    y = 3.14;
    z = suma(5, 3);
    w = multiplicar(2.5, 4.0);

    return 0;
}
```

**Resultado esperado:** ✓ Análisis exitoso sin errores

**Salida:**
```
✓ Análisis sintáctico: EXITOSO
✓ Análisis semántico: EXITOSO

TABLA DE SÍMBOLOS:
- Variables: x (int), y (float), z (int), w (float), resultado (int)
- Funciones: suma(int, int) -> int, multiplicar(float, float) -> float, main() -> int
```

---

### ❌ Prueba 02: Error - Doble declaración de variable
**Archivo:** `prueba-02-error-doble-declaracion.c`

**Descripción:** Detecta cuando una variable se declara dos veces.

**Contenido:**
```c
int x;
float y;
int x; // ERROR: x ya fue declarada
```

**Resultado esperado:** ✗ Error semántico

**Salida:**
```
ERROR_SEMANTICO [Línea: 3]: Variable 'x' ya declarada.
```

---

### ❌ Prueba 03: Error - Función declarada dos veces
**Archivo:** `prueba-03-error-funcion-repetida.c`

**Descripción:** Detecta redeclaración de funciones.

**Contenido:**
```c
int sumar(int a, int b) {
    return a + b;
}

float sumar(float x, float y) {  // ERROR
    return x + y;
}
```

**Resultado esperado:** ✗ Error semántico

**Salida:**
```
ERROR_SEMANTICO [Línea: 5]: Función 'sumar' ya declarada.
```

---

### ❌ Prueba 04: Error - Asignación incompatible
**Archivo:** `prueba-04-error-asignacion-incompatible.c`

**Descripción:** Detecta asignación de tipos incompatibles (sin conversión implícita).

**Contenido:**
```c
int x;
float y;
x = y;  // ERROR: asignación incompatible
```

**Resultado esperado:** ✗ Error semántico

**Salida:**
```
ERROR_SEMANTICO [Línea: 3]: Asignación incompatible: 'x' es 'int', se intenta asignar 'float'.
```

**Nota:** El analizador permite conversiones implícitas válidas en C (`int ↔ char`, `float ↔ double`), pero no permite `int ↔ float` sin cast explícito.

---

### ✅ Prueba 05: Programa completo válido
**Archivo:** `prueba-05-valido-completo.c`

**Descripción:** Programa más complejo con múltiples funciones, estructuras de control y operaciones.

**Características:**
- Variables globales y locales
- Múltiples funciones con parámetros
- Estructuras de control: `if-else`, `while`, `do-while`, `for`
- Llamadas a funciones con parámetros correctos
- Operaciones aritméticas válidas

**Resultado esperado:** ✓ Análisis exitoso

---

### ❌ Prueba 06: Error - Parámetros incorrectos en llamada a función
**Archivo:** `prueba-06-error-llamada-funcion.c`

**Descripción:** Detecta errores en llamadas a funciones.

**Errores detectados:**
1. Tipo de parámetro incorrecto
2. Cantidad incorrecta de parámetros (demasiados)
3. Cantidad incorrecta de parámetros (pocos)

**Contenido:**
```c
int suma(int a, int b) {
    return a + b;
}

int main() {
    int x;
    float y;
    int z;
    
    x = 10;
    y = 3.14;
    
    z = suma(x, y);      // ERROR: float en lugar de int
    z = suma(1, 2, 3);   // ERROR: 3 args en lugar de 2
    z = suma(5);         // ERROR: 1 arg en lugar de 2
    
    return 0;
}
```

**Resultado esperado:** ✗ Múltiples errores semánticos

**Salida:**
```
ERROR_SEMANTICO [Línea: 13]: Parámetro 2 de función 'suma': se esperaba 'int', se proporcionó 'float'.
ERROR_SEMANTICO [Línea: 14]: Función 'suma' espera 2 parámetros, se proporcionaron 3.
ERROR_SEMANTICO [Línea: 15]: Función 'suma' espera 2 parámetros, se proporcionaron 1.
```

---

### ❌ Prueba 07: Error - Operador módulo con flotantes
**Archivo:** `prueba-07-error-modulo-flotante.c`

**Descripción:** El operador `%` solo es válido para tipos enteros.

**Contenido:**
```c
int main() {
    float x;
    float y;
    float z;
    
    x = 10.5;
    y = 3.2;
    
    z = x % y;  // ERROR: módulo no válido para float
    
    return 0;
}
```

**Resultado esperado:** ✗ Error semántico

**Salida:**
```
ERROR_SEMANTICO [Línea: 9]: Operador módulo no válido para tipos flotantes.
```

---

### ❌ Prueba 08: Error - Variable no declarada
**Archivo:** `prueba-08-error-variable-no-declarada.c`

**Descripción:** Detecta uso de variables sin declarar.

**Contenido:**
```c
int main() {
    int x;
    
    x = 10;
    y = 20;              // ERROR: 'y' no declarada
    resultado = x + y;   // ERROR: 'resultado' no declarada
    
    return 0;
}
```

**Resultado esperado:** ✗ Múltiples errores semánticos

**Salida:**
```
ERROR_SEMANTICO [Línea: 5]: Variable 'y' no declarada.
ERROR_SEMANTICO [Línea: 6]: Variable 'resultado' usada sin declarar.
ERROR_SEMANTICO [Línea: 6]: Variable 'y' usada sin declarar.
```

---

### ❌ Prueba 09: Error - Función no declarada
**Archivo:** `prueba-09-error-funcion-no-declarada.c`

**Descripción:** Detecta llamadas a funciones no declaradas.

**Contenido:**
```c
int main() {
    int x;
    int y;
    int z;
    
    x = 10;
    y = 20;
    
    z = multiplicar(x, y);    // ERROR: función no declarada
    z = calcular(x, y, 5);    // ERROR: función no declarada
    
    return 0;
}
```

**Resultado esperado:** ✗ Errores semánticos

**Salida:**
```
ERROR_SEMANTICO [Línea: 9]: Función 'multiplicar' no declarada.
ERROR_SEMANTICO [Línea: 10]: Función 'calcular' no declarada.
```

---

## Tabla de Símbolos

La tabla de símbolos mantiene información sobre:
- **Variables:** nombre y tipo
- **Funciones:** nombre, tipo de retorno, y lista de parámetros (tipo y nombre)

Se utiliza para todas las validaciones semánticas:
- Control de doble declaración
- Verificación de uso de identificadores
- Validación de tipos en asignaciones y expresiones
- Verificación de llamadas a funciones

---

## Reglas de Compatibilidad de Tipos

### Conversiones Implícitas Permitidas
```
int ↔ char      (permitido)
float ↔ double  (permitido)
```

### Conversiones NO Permitidas sin cast
```
int ↔ float     (requiere cast explícito)
int ↔ double    (requiere cast explícito)
char ↔ float    (requiere cast explícito)
```

### Promoción en Operaciones Aritméticas
En expresiones como `x + y`, el tipo resultado sigue estas reglas:
1. Si alguno es `double` → resultado es `double`
2. Si alguno es `float` → resultado es `float`
3. Si alguno es `long` → resultado es `long`
4. Por defecto → resultado es `int`

### Operaciones Relacionales y Lógicas
Los operadores `<`, `>`, `<=`, `>=`, `==`, `!=`, `&&`, `||` siempre retornan `int`.

---

## Limitaciones Conocidas

1. **Ámbitos simplificados:** Todas las variables se consideran en un único ámbito global (según requerimiento de la consigna)
2. **Sin punteros:** No se validan tipos puntero
3. **Sin arreglos:** No se validan arreglos
4. **Sin structs:** No se validan estructuras
5. **Funciones sin implementación completa de `void`**
6. **No se valida el flujo de control** (ej: `return` en funciones no-void)

---

## Errores Detectados

### Errores Léxicos
- Caracteres no reconocidos
- Constantes mal formadas

### Errores Sintácticos
- Falta de punto y coma
- Paréntesis/llaves sin cerrar
- Expresiones mal formadas
- Declaraciones inválidas

### Errores Semánticos
- ✓ Doble declaración de variables
- ✓ Doble declaración de funciones
- ✓ Uso de variables no declaradas
- ✓ Uso de funciones no declaradas
- ✓ Asignación de tipos incompatibles
- ✓ Cantidad incorrecta de parámetros en llamadas
- ✓ Tipos incorrectos de parámetros en llamadas
- ✓ Operador módulo con tipos flotantes

---