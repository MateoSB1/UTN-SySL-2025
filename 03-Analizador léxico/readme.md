# Trabajo Práctico 03 - Analizador léxico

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

Haciendo uso de Flex y Bison, implementar en C un programa que realice el análisis léxico,
sintáctico y semántico de un archivo fuente del lenguaje C generando su respectivo reporte
sobre el análisis realizado. El mismo será un modelo simplificado que solamente realizará
determinadas validaciones léxicas, sintácticas y semánticas.


### Consideraciones:
Categorías léxicas a reconocer:
● Constantes (Entera decimal, entera octal, entera hexadecimal, real, carácter)
● Literal cadena
● Palabras reservadas (distinguir entre tipo de dato, estructuras de control y otros)
● Identificadores
● Caracteres de puntuación y operadores de C.

Criterio para el manejo de errores y resultado del análisis:
● Si el proceso no detecta ningún error, deberá indicar que el archivo analizado es
válido.
● Caso contrario, al detectar un error (ya sea léxico, sintáctico o semántico), imprimir
un mensaje error y terminar la aplicación.
● Los mensajes de error deben contener el mayor detalle posible, agregando la
ubicación en el código y todo lo que considere útil para que un desarrollador pueda
solucionarlo.

Construcción del ejecutable:
● El programa debe recibir el path del archivo de entrada por parámetro desde la línea
de comandos al momento de ejecución. Ej: analizador.exe fuente.c.
● Realizar un Makefile que construya la aplicación final tanto para Windows como para
Unix (Linux/Mac).
● Se debe agregar en el README una sección que explique claramente cuáles son
los comandos para construir el ejecutable y cuales son los comandos para testearlo.

Pruebas:
● Crear diferentes archivos fuente .c que prueben los diferentes casos que el
analizador puede detectar. Algunos contendrán código válido, otros tendrán errores
léxicos, sintácticos o semánticos.
● Hacer un informe en una sección del README detallando cada uno de los casos de
prueba, indicando que se quiere probar y cual es la salida del analizador.


Objetivos incrementales:
● Realizar el analizador léxico haciendo uso de Flex.
● Reconocer todas las categorías indicadas.
● Mostrar por consola un mensaje por cada categoría reconocida, o el mensaje de
error de ser necesario. (por ahora sólo se mostrarán por pantalla dado que no lo
tenemos integrado con Bison).
● Realizar el Makefile para esta parte de la aplicación.
● Realizar los archivos de prueba para el análisis léxico y su informe en el README.
---

## Descripción de la solución

El analizador léxico ha sido implementado utilizando **Flex** y reconoce todas las categorías léxicas especificadas en el enunciado. La solución incluye:

### Características implementadas:
- **Reconocimiento completo de tokens:** Constantes, literales, palabras reservadas, identificadores y operadores
- **Manejo de errores detallado:** Detección y reporte de errores léxicos con ubicación precisa
- **Clasificación de palabras reservadas:** Separación por tipos (tipos de datos, control de flujo, almacenamiento, etc.)
- **Soporte para comentarios:** Reconocimiento de comentarios de línea (//) y multilínea (/* */)
- **Control de líneas:** Seguimiento del número de línea para reportes de error precisos

### Categorías de tokens reconocidas:
- `CONSTANTE_ENTERA_DECIMAL`: Números decimales (123, 456)
- `CONSTANTE_ENTERA_OCTAL`: Números octales (0123, 0456)
- `CONSTANTE_ENTERA_HEXA`: Números hexadecimales (0xFF, 0x123)
- `CONSTANTE_REAL`: Números reales (3.14, 2.5e-3)
- `CONSTANTE_CARACTER`: Caracteres ('a', '\n')
- `LITERAL_CADENA`: Cadenas de texto ("Hello World")
- `PALABRA_RESERVADA_TIPO`: int, char, float, etc.
- `PALABRA_RESERVADA_CONTROL`: if, while, for, etc.
- `IDENTIFICADOR`: Nombres de variables y funciones
- `OPERADOR_*`: Diversos tipos de operadores
- `PUNTUACION`: Símbolos de puntuación

---

## Cómo compilar y ejecutar

### Compilación
```bash
make
```

### Ejecución
```bash
./analizador prueba1.c
```

### Ejecutar pruebas
```bash
make test
```

### Limpiar
```bash
make clean
```

---

## Casos de prueba

### Resumen de casos de prueba

| Archivo | Propósito | Resultado esperado |
|---------|-----------|-------------------|
| `prueba1.c` | Código válido básico | ✅ Válido |
| `prueba2.c` | Constantes numéricas | ✅ Válido |
| `prueba3.c` | Operadores y expresiones | ✅ Válido |
| `prueba4.c` | Error en constante octal | ❌ Error léxico |
| `prueba5.c` | String sin cerrar | ❌ Error léxico |
| `prueba6.c` | Caracteres internacionales | ✅ Válido |

### Casos detallados

### Archivo: `prueba1.c` (Código válido básico)
**Propósito:** Probar reconocimiento de tokens básicos sin errores

**Contenido:**
```c
#include <stdio.h>

int main() {
    int a = 10;
    float b = 3.14;
    char c = 'x';

    if (a > 5) {
        printf("Hola mundo\n");
    }

    return 0;
}
```

**Salida esperada:**
```
PALABRA_RESERVADA_PREPRODUCCION en linea 1: #include
OPERADOR_RELACIONAL en linea 1: <
IDENTIFICADOR en linea 1: stdio
OPERADOR_ACCESO en linea 1: .
IDENTIFICADOR en linea 1: h
OPERADOR_RELACIONAL en linea 1: >
PALABRA_RESERVADA_TIPO en linea 3: int
IDENTIFICADOR en linea 3: main
PUNTUACION en linea 3: (
PUNTUACION en linea 3: )
PUNTUACION en linea 3: {
PALABRA_RESERVADA_TIPO en linea 4: int
IDENTIFICADOR en linea 4: a
OPERADOR_ASIGNACION en linea 4: =
CONSTANTE_ENTERA_DECIMAL en linea 4: 10
PUNTUACION en linea 4: ;
PALABRA_RESERVADA_TIPO en linea 5: float
IDENTIFICADOR en linea 5: b
OPERADOR_ASIGNACION en linea 5: =
CONSTANTE_REAL en linea 5: 3.14
PUNTUACION en linea 5: ;
PALABRA_RESERVADA_TIPO en linea 6: char
IDENTIFICADOR en linea 6: c
OPERADOR_ASIGNACION en linea 6: =
CONSTANTE_CARACTER en linea 6: 'x'
PUNTUACION en linea 6: ;
PALABRA_RESERVADA_CONTROL en linea 8: if
PUNTUACION en linea 8: (
IDENTIFICADOR en linea 8: a
OPERADOR_RELACIONAL en linea 8: >
CONSTANTE_ENTERA_DECIMAL en linea 8: 5
PUNTUACION en linea 8: )
PUNTUACION en linea 8: {
IDENTIFICADOR en linea 9: printf
PUNTUACION en linea 9: (
LITERAL_CADENA en linea 9: "Hola mundo\n"
PUNTUACION en linea 9: )
PUNTUACION en linea 9: ;
PUNTUACION en linea 10: }
PALABRA_RESERVADA_OTRO en linea 12: return
CONSTANTE_ENTERA_DECIMAL en linea 12: 0
PUNTUACION en linea 12: ;
PUNTUACION en linea 13: }
Analisis lexico finalizado: archivo valido.
```

### Archivo: `prueba2.c` (Constantes numéricas)
**Propósito:** Verificar reconocimiento de diferentes tipos de constantes numéricas

**Contenido:**
```c
#include <stdio.h>

int main() {
    int decimal = 123;
    int octal = 0123;
    int hexa = 0xFF;

    float real = 3.14159;
    float cientifico = 2.5e-3;
    
    return 0;
}
```

**Salida esperada:**
```
PALABRA_RESERVADA_PREPRODUCCION en linea 1: #include
OPERADOR_RELACIONAL en linea 1: <
IDENTIFICADOR en linea 1: stdio
OPERADOR_ACCESO en linea 1: .
IDENTIFICADOR en linea 1: h
OPERADOR_RELACIONAL en linea 1: >
PALABRA_RESERVADA_TIPO en linea 3: int
IDENTIFICADOR en linea 3: main
PUNTUACION en linea 3: (
PUNTUACION en linea 3: )
PUNTUACION en linea 3: {
PALABRA_RESERVADA_TIPO en linea 4: int
IDENTIFICADOR en linea 4: decimal
OPERADOR_ASIGNACION en linea 4: =
CONSTANTE_ENTERA_DECIMAL en linea 4: 123
PUNTUACION en linea 4: ;
PALABRA_RESERVADA_TIPO en linea 5: int
IDENTIFICADOR en linea 5: octal
OPERADOR_ASIGNACION en linea 5: =
CONSTANTE_ENTERA_OCTAL en linea 5: 0123
PUNTUACION en linea 5: ;
PALABRA_RESERVADA_TIPO en linea 6: int
IDENTIFICADOR en linea 6: hexa
OPERADOR_ASIGNACION en linea 6: =
CONSTANTE_ENTERA_HEXA en linea 6: 0xFF
PUNTUACION en linea 6: ;
PALABRA_RESERVADA_TIPO en linea 8: float
IDENTIFICADOR en linea 8: real
OPERADOR_ASIGNACION en linea 8: =
CONSTANTE_REAL en linea 8: 3.14159
PUNTUACION en linea 8: ;
PALABRA_RESERVADA_TIPO en linea 9: float
IDENTIFICADOR en linea 9: cientifico
OPERADOR_ASIGNACION en linea 9: =
CONSTANTE_REAL en linea 9: 2.5e-3
PUNTUACION en linea 9: ;
PALABRA_RESERVADA_OTRO en linea 11: return
CONSTANTE_ENTERA_DECIMAL en linea 11: 0
PUNTUACION en linea 11: ;
PUNTUACION en linea 12: }
Analisis lexico finalizado: archivo valido.
```

### Archivo: `prueba3.c` (Operadores y expresiones)
**Propósito:** Probar reconocimiento de diferentes tipos de operadores

**Contenido:**
```c
#include <stdio.h>

int main() {
    int a, b, c;
    a = b + c * 2;
    if (a >= b && b != c || !a) {
        a += 5;
        b++;
    }
    return a << 2;
}
```

**Salida esperada:**
```
PALABRA_RESERVADA_PREPRODUCCION en linea 1: #include
OPERADOR_RELACIONAL en linea 1: <
IDENTIFICADOR en linea 1: stdio
OPERADOR_ACCESO en linea 1: .
IDENTIFICADOR en linea 1: h
OPERADOR_RELACIONAL en linea 1: >
PALABRA_RESERVADA_TIPO en linea 3: int
IDENTIFICADOR en linea 3: main
PUNTUACION en linea 3: (
PUNTUACION en linea 3: )
PUNTUACION en linea 3: {
PALABRA_RESERVADA_TIPO en linea 4: int
IDENTIFICADOR en linea 4: a
PUNTUACION en linea 4: ,
IDENTIFICADOR en linea 4: b
PUNTUACION en linea 4: ,
IDENTIFICADOR en linea 4: c
PUNTUACION en linea 4: ;
IDENTIFICADOR en linea 5: a
OPERADOR_ASIGNACION en linea 5: =
IDENTIFICADOR en linea 5: b
OPERADOR_ARITMETICO en linea 5: +
IDENTIFICADOR en linea 5: c
OPERADOR_ARITMETICO en linea 5: *
CONSTANTE_ENTERA_DECIMAL en linea 5: 2
PUNTUACION en linea 5: ;
PALABRA_RESERVADA_CONTROL en linea 6: if
PUNTUACION en linea 6: (
IDENTIFICADOR en linea 6: a
OPERADOR_RELACIONAL en linea 6: >=
IDENTIFICADOR en linea 6: b
OPERADOR_LOGICO en linea 6: &&
IDENTIFICADOR en linea 6: b
OPERADOR_IGUALDAD en linea 6: !=
IDENTIFICADOR en linea 6: c
OPERADOR_LOGICO en linea 6: ||
OPERADOR_LOGICO en linea 6: !
IDENTIFICADOR en linea 6: a
PUNTUACION en linea 6: )
PUNTUACION en linea 6: {
IDENTIFICADOR en linea 7: a
OPERADOR_ASIGNACION_COMPUESTA en linea 7: +=
CONSTANTE_ENTERA_DECIMAL en linea 7: 5
PUNTUACION en linea 7: ;
IDENTIFICADOR en linea 8: b
OPERADOR_INCREMENTO en linea 8: ++
PUNTUACION en linea 8: ;
PUNTUACION en linea 9: }
PALABRA_RESERVADA_OTRO en linea 10: return
IDENTIFICADOR en linea 10: a
OPERADOR_DESPLAZAMIENTO en linea 10: <<
CONSTANTE_ENTERA_DECIMAL en linea 10: 2
PUNTUACION en linea 10: ;
PUNTUACION en linea 11: }
Analisis lexico finalizado: archivo valido.
```

### Archivo: `prueba4.c` (Error léxico - Constante octal inválida)
**Propósito:** Probar detección de errores en constantes octales

**Contenido:**
```c
#include <stdio.h>

int main() {
    int invalido = 0189;
    return 0;
}
```

**Salida esperada:**
```
PALABRA_RESERVADA_PREPRODUCCION en linea 1: #include
OPERADOR_RELACIONAL en linea 1: <
IDENTIFICADOR en linea 1: stdio
OPERADOR_ACCESO en linea 1: .
IDENTIFICADOR en linea 1: h
OPERADOR_RELACIONAL en linea 1: >
PALABRA_RESERVADA_TIPO en linea 3: int
IDENTIFICADOR en linea 3: main
PUNTUACION en linea 3: (
PUNTUACION en linea 3: )
PUNTUACION en linea 3: {
PALABRA_RESERVADA_TIPO en linea 4: int
IDENTIFICADOR en linea 4: invalido
OPERADOR_ASIGNACION en linea 4: =
ERROR_LEXICO: Constante octal invalida '0189' en linea 4
```

### Archivo: `prueba5.c` (Error léxico - String sin cerrar)
**Propósito:** Probar detección de strings no terminados

**Contenido:**
```c
#include <stdio.h>

int main() {
    char* mensaje = "String sin cerrar
    return 0;
}
```

**Salida esperada:**
```
PALABRA_RESERVADA_PREPRODUCCION en linea 1: #include
OPERADOR_RELACIONAL en linea 1: <
IDENTIFICADOR en linea 1: stdio
OPERADOR_ACCESO en linea 1: .
IDENTIFICADOR en linea 1: h
OPERADOR_RELACIONAL en linea 1: >
PALABRA_RESERVADA_TIPO en linea 3: int
IDENTIFICADOR en linea 3: main
PUNTUACION en linea 3: (
PUNTUACION en linea 3: )
PUNTUACION en linea 3: {
PALABRA_RESERVADA_TIPO en linea 4: char
OPERADOR_ARITMETICO en linea 4: *
IDENTIFICADOR en linea 4: mensaje
OPERADOR_ASIGNACION en linea 4: =
ERROR_LEXICO: String sin cerrar '"String sin cerrar' en linea 4
```

### Archivo: `prueba6.c` (Caracteres no pertenecientes al español)
**Propósito:** Probar reconocimiento de caracteres de otros idiomas sin errores
**Contenido:**
```c
#include <stdio.h>

int main() {
    char* caracterRaro1 = "Привет, мир";
    char* caracterRaro2 = "こんにちは世界";
    char* caracterRaro3 = "há maçãs";
    char* caracterRaro4 = "გამარჯობა სამყარო";
    char* caracterRaro5 = "γεια σου κόσμε";

    return 0;
}
```

**Salida esperada:**
```
PALABRA_RESERVADA_PREPRODUCCION en linea 1: #include
OPERADOR_RELACIONAL en linea 1: <
IDENTIFICADOR en linea 1: stdio
OPERADOR_ACCESO en linea 1: .
IDENTIFICADOR en linea 1: h
OPERADOR_RELACIONAL en linea 1: >
PALABRA_RESERVADA_TIPO en linea 3: int
IDENTIFICADOR en linea 3: main
PUNTUACION en linea 3: (
PUNTUACION en linea 3: )
PUNTUACION en linea 3: {
PALABRA_RESERVADA_TIPO en linea 4: char
OPERADOR_ARITMETICO en linea 4: *
IDENTIFICADOR en linea 4: caracterRaro1
OPERADOR_ASIGNACION en linea 4: =
LITERAL_CADENA en linea 4: "Привет, мир"
PUNTUACION en linea 4: ;
PALABRA_RESERVADA_TIPO en linea 5: char
OPERADOR_ARITMETICO en linea 5: *
IDENTIFICADOR en linea 5: caracterRaro2
OPERADOR_ASIGNACION en linea 5: =
LITERAL_CADENA en linea 5: "こんにちは世界"
PUNTUACION en linea 5: ;
PALABRA_RESERVADA_TIPO en linea 6: char
OPERADOR_ARITMETICO en linea 6: *
IDENTIFICADOR en linea 6: caracterRaro3
OPERADOR_ASIGNACION en linea 6: =
LITERAL_CADENA en linea 6: "há maçãs"
PUNTUACION en linea 6: ;
PALABRA_RESERVADA_TIPO en linea 7: char
OPERADOR_ARITMETICO en linea 7: *
IDENTIFICADOR en linea 7: caracterRaro4
OPERADOR_ASIGNACION en linea 7: =
LITERAL_CADENA en linea 7: "გამარჯობა სამყარო"
PUNTUACION en linea 7: ;
PALABRA_RESERVADA_TIPO en linea 8: char
OPERADOR_ARITMETICO en linea 8: *
IDENTIFICADOR en linea 8: caracterRaro5
OPERADOR_ASIGNACION en linea 8: =
LITERAL_CADENA en linea 8: "γεια σου κόσμε"
PUNTUACION en linea 8: ;
PALABRA_RESERVADA_OTRO en linea 10: return
CONSTANTE_ENTERA_DECIMAL en linea 10: 0
PUNTUACION en linea 10: ;
PUNTUACION en linea 11: }
Analisis lexico finalizado: archivo valido.
```

---

## Contenido de la carpeta

```
03-Analizador léxico/
├── scanner.l                # Especificación del analizador léxico en Flex
├── scanner_comentarios.l    # Especificación del analizador léxico en Flex con comentarios descriptivos
├── Makefile                 # Automatización de compilación y pruebas
├── README.md                # Este archivo
├── prueba1.c                # Caso de prueba: código válido básico
├── prueba2.c                # Caso de prueba: constantes numéricas
├── prueba3.c                # Caso de prueba: operadores
├── prueba4.c                # Caso de prueba: error en constante octal
├── prueba5.c                # Caso de prueba: string sin cerrar
├── prueba6.c                # Caso de prueba: caracteres no presentes en el español
└── analizador               # Ejecutable generado (después de compilar)
```

---

## Conclusión

El analizador léxico implementado cumple con los siguientes requerimientos:

- **Reconocimiento completo** de todas las categorías léxicas especificadas
- **Manejo robusto de errores** con mensajes detallados y ubicación precisa
- **Clasificación adecuada** de palabras reservadas por tipos
- **Makefile funcional** para compilación y pruebas automatizadas
- **Casos de prueba exhaustivos** que cubren escenarios válidos y errores léxicos
- **Documentación completa** con ejemplos de uso y salidas esperadas