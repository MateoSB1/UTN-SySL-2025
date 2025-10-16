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

---

## Contenido de la carpeta

```
03-Analizador léxico/
├── scanner.l                # Especificación del analizador léxico en Flex
├── scanner_comentarios.l    # Especificación del analizador léxico en Flex con comentarios descriptivos
├── Makefile                 # Automatización de compilación y pruebas
└── README.md                # Este archivo

```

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


### Casos detallados

---

## Conclusión

El analizador sintáctico implementado cumple con los siguientes requerimientos:

- **Reconocimiento completo** de todas las categorías léxicas especificadas