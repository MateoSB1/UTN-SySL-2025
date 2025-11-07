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
├── scanner.l              # Analizador léxico
├── parser.y               # Analizador sintáctico + validaciones semánticas
├── symbol_table.h         # Header de tabla de símbolos
├── symbol_table.c         # Implementación de tabla de símbolos
├── Makefile               # Sistema de build
├── readme.md              # Este archivo
└── pruebas/               # Casos de prueba
    ├── prueba-01-valido.c
    └── prueba-02-error-doble-declaracion.c
```

---

## Cómo construir el ejecutable

### Compilar el analizador:
```bash
make
```

### Limpiar archivos generados:
```bash
make clean
```

---

## Cómo ejecutar las pruebas

### Ejecutar todas las pruebas:
```bash
make test
```

### Ejecutar una prueba específica:
```bash
./analizador pruebas/prueba-01-valido.c
./analizador pruebas/prueba-02-error-doble-declaracion.c
```

---

## Casos de prueba

### Prueba 01: Programa válido

**Archivo:** `pruebas/prueba-01-valido.c`

**Descripción:** Programa con múltiples declaraciones de variables y funciones sin errores semánticos.

**Código:**
```c
/* Prueba 01: Programa válido sin errores semánticos */

int x;
float y;

int main()
{
    int resultado;
    
    int suma(int a, int b);
    
    float multiplicar(float a, float b)
    {
        return a * b;
    }
    
    int z;
    float w;
    
    resultado = suma(x, z);
    w = multiplicar(y, 3.14);
    
    if (resultado > 0)
    {
        return 1;
    }
    
    return 0;
}
```

**Salida esperada:**
```
=== Iniciando análisis de: pruebas/prueba-01-valido.c ===

  [INFO] Variable declarada: 'x' de tipo 'int' (línea 3)
  [INFO] Variable declarada: 'y' de tipo 'float' (línea 4)
  [INFO] Variable declarada: 'resultado' de tipo 'int' (línea 8)
  [INFO] Función declarada: 'suma' retorna 'int' (línea 11)
         Parámetros: int a, int b
  [INFO] Función declarada: 'multiplicar' retorna 'float' (línea 16)
         Parámetros: float a, float b
  [INFO] Variable declarada: 'z' de tipo 'int' (línea 20)
  [INFO] Variable declarada: 'w' de tipo 'float' (línea 21)
  [INFO] Función declarada: 'main' retorna 'int' (línea 29)

=== Resultado del análisis ===
✓ Análisis sintáctico finalizado: archivo válido.
  - Total de errores: 0
```

**Resultado:** ✅ **VÁLIDO** - No se detectan errores semánticos

---

### Prueba 02: Error semántico - Doble declaración de variable

**Archivo:** `pruebas/prueba-02-error-doble-declaracion.c`

**Descripción:** Intento de declarar una variable con el mismo nombre dos veces.

**Código:**
```c
/* Prueba 02: Error semántico - Variable declarada dos veces */

int x;
float y;
int x; // ERROR: x ya fue declarada

int main()
{
    return 0;
}
```

**Salida esperada:**
```
=== Iniciando análisis de: pruebas/prueba-02-error-doble-declaracion.c ===

  [INFO] Variable declarada: 'x' de tipo 'int' (línea 3)
  [INFO] Variable declarada: 'y' de tipo 'float' (línea 4)
ERROR_SEMANTICO [Línea: 5]: Variable 'x' ya fue declarada
```

**Resultado:** ❌ **ERROR SEMÁNTICO** - Se detecta doble declaración de la variable `x`