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
- ✅ Detección de doble declaración de variables y funciones
- ✅ Control de tipos en asignaciones y expresiones
- ✅ Validación de parámetros en llamadas a funciones (cantidad y tipos)
- ✅ Control de operadores (módulo con flotantes)
- ✅ Validación de variables y funciones declaradas
- ✅ Validación de tipo de retorno de `main()` (debe ser `int`)
- ✅ Validación de tipo de expresión en `return`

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
    ├── prueba-05-error-llamada-funcion.c.c
    ├── prueba-06-error-modulo-flotante.c
    ├── prueba-07-error-variable-no-declarada.c
    ├── prueba-08-error-funcion-no-declarada.c
    ├── prueba-09-error-main-no-retorna-int.c
    ├── prueba-10-error-return-type.c
    ├── prueba-11-error-void-return-valor.c
    ├── prueba-12_error-int-sin-return.c
    ├── prueba-13-valido-promocion-tipos.c
    └── prueba-14-valido-return-correcto.c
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

### Resumen de Pruebas

| # | Archivo | Tipo | Validación Semántica | Resultado Esperado |
|---|---------|------|---------------------|-------------------|
| 01 | `prueba-01-valido.c` | ✅ Válido | Programa básico sin errores | Sin errores |
| 02 | `prueba-02-error-doble-declaracion.c` | ❌ Error | Doble declaración de variable | `Variable 'x' ya declarada` |
| 03 | `prueba-03-error-funcion-repetida.c` | ❌ Error | Doble declaración de función | `Función 'sumar' con la misma firma ya declarada` |
| 04 | `prueba-04-error-asignacion-incompatible.c` | ❌ Error | Asignación de tipos incompatibles | `Asignación incompatible: 'int' ← 'float'` |
| 05 | `prueba-05-error-llamada-funcion.c.c` | ❌ Error | Parámetros incorrectos en llamada | `Función espera 2 parámetros, se proporcionaron 3` |
| 06 | `prueba-06-error-modulo-flotante.c` | ❌ Error | Operador módulo con flotantes | `Operador módulo no válido para tipos flotantes` |
| 07 | `prueba-07-error-variable-no-declarada.c` | ❌ Error | Variable no declarada | `Variable 'y' no declarada` |
| 08 | `prueba-08-error-funcion-no-declarada.c` | ❌ Error | Función no declarada | `Función 'multiplicar' no declarada` |
| 09 | `prueba-09-error-main-no-retorna-int.c` | ❌ Error | `main()` debe retornar `int` | `La función 'main' debe retornar 'int', no 'void'` |
| 10 | `prueba-10-error-return-type.c` | ❌ Error | Tipo de retorno incompatible | `se esperaba 'int', se obtuvo 'float'` |
| 11 | `prueba-11-error-void-return-valor.c` | ❌ Error | Función `void` retorna valor | `Función 'void' no debe retornar un valor` |
| 12 | `prueba-12_error-int-sin-return.c` | ❌ Error | Función sin retornar valor | `Función debe retornar un valor de tipo 'int'` |
| 13 | `prueba-13-valido-promocion-tipos.c` | ✅ Válido | Promoción implícita `int→float` | Sin errores |
| 14 | `prueba-14-valido-return-correcto.c` | ✅ Válido | Returns con tipos correctos | Sin errores |

### Ejecución de Pruebas

Para ejecutar todas las pruebas automáticamente:

```bash
make test
```

**Salida esperada:**
```
📊 Resultado: 14 pasaron / 0 fallaron (de 14)
✓ Todas las pruebas pasaron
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
int ↔ char      (bidireccional)
float ↔ double  (bidireccional)
int → float     (promoción permitida)
int → double    (promoción permitida)
char → float    (promoción permitida)
char → double   (promoción permitida)
```

### Conversiones NO Permitidas sin cast
```
float → int     (requiere cast explícito - pérdida de precisión)
double → int    (requiere cast explícito - pérdida de precisión)
float → char    (requiere cast explícito)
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
- ✓ Función `main()` debe retornar `int`
- ✓ Tipo de retorno incompatible en funciones
- ✓ Función `void` retorna valor
- ✓ Función no-void sin retornar valor

---