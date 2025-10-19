# Trabajo Práctico 04 - Analizador Sintáctico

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

Haciendo uso de Flex y Bison, implementar en C un programa que realice el análisis léxico, sintáctico y semántico de un archivo fuente del lenguaje C generando su respectivo reporte sobre el análisis realizado. El mismo será un modelo simplificado que solamente realizará determinadas validaciones léxicas, sintácticas y semánticas.

### Consideraciones:

**Categorías léxicas a reconocer:**
- Constantes (Entera decimal, entera octal, entera hexadecimal, real, carácter)
- Literal cadena
- Palabras reservadas (distinguir entre tipo de dato, estructuras de control y otros)
- Identificadores
- Caracteres de puntuación y operadores de C

**Criterio para el manejo de errores y resultado del análisis:**
- Si el proceso no detecta ningún error, deberá indicar que el archivo analizado es válido.
- Caso contrario, al detectar un error (ya sea léxico, sintáctico o semántico), imprimir un mensaje error y terminar la aplicación.
- Los mensajes de error deben contener el mayor detalle posible, agregando la ubicación en el código y todo lo que considere útil para que un desarrollador pueda solucionarlo.

**Construcción del ejecutable:**
- El programa debe recibir el path del archivo de entrada por parámetro desde la línea de comandos al momento de ejecución. Ej: analizador.exe fuente.c.
- Realizar un Makefile que construya la aplicación final tanto para Windows como para Unix (Linux/Mac).
- Se debe agregar en el README una sección que explique claramente cuáles son los comandos para construir el ejecutable y cuales son los comandos para testearlo.

**Pruebas:**
- Crear diferentes archivos fuente .c que prueben los diferentes casos que el analizador puede detectar. Algunos contendrán código válido, otros tendrán errores léxicos, sintácticos o semánticos.
- Hacer un informe en una sección del README detallando cada uno de los casos de prueba, indicando que se quiere probar y cual es la salida del analizador.

**Objetivos incrementales:**
- Realizar la integración con Bison de lo ya realizado en Flex. 
- Crear las producciones para las validaciones sintácticas (ir de a poco, desde lo más  sencillo primero, probando y agregando nuevas producciones). 
- Adaptar el Makefile para construir esta nueva versión de la aplicación. 
- Realizar los archivos de prueba para el análisis sintáctico y su informe en el 
README. 

---

## Descripción de la solución

El proyecto implementa un analizador sintáctico para un subconjunto del lenguaje C utilizando la integración de Flex (analizador léxico) y Bison (analizador sintáctico).

**Componentes principales:**
- `scanner.l`: Especificación del analizador léxico que reconoce tokens del lenguaje C
- `parser.y`: Gramática y reglas sintácticas definidas en Bison
- `Makefile`: Sistema de build automatizado que integra Flex + Bison + GCC

**Funcionalidades implementadas:**
- Análisis léxico completo (constantes, identificadores, operadores, palabras reservadas)
- Análisis sintáctico de declaraciones de variables y funciones básicas
- Detección y reporte de errores léxicos y sintácticos
- Integración completa de las herramientas de compilación

---

## Contenido de la carpeta

```
04-Analizador Sintáctico/
├── scanner.l              # Analizador léxico (Flex)
├── parser.y               # Analizador sintáctico (Bison)
├── Makefile               # Sistema de build automatizado
├── readme.md              # Este archivo
└── prueba_expresiones.c   # Archivo de prueba para expresiones
```

**Archivos generados durante la compilación:**
- `lex.yy.c` - Código C generado por Flex
- `parser.tab.c` y `parser.tab.h` - Código C y headers generados por Bison
- `lex.yy.c` y `lex.yy.o` - Archivos objeto compilados
- `analizador` - Ejecutable final
- `.debug_0` - Archivo de control de debug (DEBUG=0 por defecto)

---

## Cómo compilar y ejecutar

### Requisitos previos
- **Flex** (analizador léxico)
- **Bison** (generador de parsers)
- **GCC** (compilador C)
- **Make** (sistema de build)

### Compilación
```bash
make
```
Este comando ejecuta automáticamente:
1. `flex scanner.l` - Genera el analizador léxico
2. `bison -d parser.y` - Genera el analizador sintáctico
3. `gcc -c` - Compila todos los archivos objeto
4. `gcc -ll` - Enlaza con la librería Flex para generar `analizador`

### Ejecución
```bash
./analizador <archivo_fuente.c>
```

### Ejecutar pruebas
```bash
make test
```
Ejecuta automáticamente el analizador con todos los archivos `prueba*.c` disponibles.

### Opciones adicionales
```bash
make DEBUG=1    # Compilar con debug de Bison habilitado
make clean      # Limpiar archivos generados
make help       # Ver comandos disponibles
```

---

## Casos de prueba

### Resumen de casos de prueba


### Casos detallados

---

## Conclusión

El analizador sintáctico implementado cumple con los siguientes requerimientos:

- **Reconocimiento completo** de todas las categorías léxicas especificadas