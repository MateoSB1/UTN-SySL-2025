# Trabajo Práctico 02 - Autómata Finito Determinístico para Constantes Enteras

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

Implementar en C un programa que permita validar las distintas de constantes enteras de
C (Decimal, Octal, Hexadecimal). El mismo deberá leer palabras separadas por “,” de un
archivo de entrada (.txt) y que imprima por pantalla cada palabra indicando si es válida o no.
El programa debe contemplar la implementación de un autómata finito determinístico
(AFD) para la validación de palabras según estado final.

### Consideraciones:
 - El programa debe recibir el path del archivo de entrada por parámetro desde la línea
de comandos al momento de ejecución. Ej: programa.exe constantes_enteras.txt.
Investigue como hacer un programa “comando” y el uso de los parámetros argc y
argv en la función main de C.
- El archivo de entrada debe ser leído caracter por caracter y utilizar la “,” como
caracter centinela para marcar el fin de una palabra. Haga uso de la función
getc(FILE *stream).
- El AFD debe estar implementado con una matriz que represente su tabla de
transiciones. Es necesario que el AFD sea completo por lo cual deberá tener estado
de rechazo.
- En el README.md del proyecto agregar la imagen del grafo del AFD utilizado y
armar su tabla de transiciones utilizando markdown.
- Generar la imagen del AFD a partir del uso de la herramienta Graphviz
https://graphviz.org/doc/info/lang.html (subir el .dot creado para armar el grafo).
- Crear y subir un archivo de entrada de prueba que contenga todos tipos diferentes
de constantes enteras como también algunas invalidas para probar los distintos
casos.
- Crear un makefile que compile el programa y que contenga una tarea que permita
ejecutar el programa comando recibiendo como parámetro el archivo de prueba
creado.
---

## Descripción de la solución

Este proyecto implementa un analizador léxico para constantes enteras del lenguaje C mediante un Autómata Finito Determinístico (AFD). El programa puede reconocer y validar tres tipos de constantes:

- **Decimales**: Números en base 10 (ej: 123, 456)
- **Octales**: Números en base 8 que comienzan con 0 (ej: 0123, 0777)
- **Hexadecimales**: Números en base 16 que comienzan con 0x o 0X (ej: 0x1A, 0xFF)

## Cómo compilar y ejecutar

### Compilación
```bash
make
```

### Ejecución
```bash
./afd_program test_input.txt
```

O con cualquier archivo de entrada:
```bash
./afd_program archivo_entrada.txt
```

### Ejecución con archivo de prueba
```bash
make test
```

### Limpiar archivos compilados
```bash
make clean
```

## Ejemplo de ejecución

### Archivo de entrada (`test_input.txt`):
```
123,0,0123,0x1A,0xFF,0b101,999,0x,0888,abc,12x,0xGHI
```

### Salida del programa:
```
123 es válida
0 es válida
0123 es válida
0x1A es válida
0xFF es válida
0b101 es inválida
999 es válida
0x es inválida
0888 es inválida
abc es inválida
12x es inválida
0xGHI es inválida
```

## Contenido de la carpeta
- `readme.md`: Documentación del proyecto
- `main.h`: Declaraciones del programa principal
- `main.c`: Implementación del programa principal y manejo de archivos
- `afd.h`: Declaraciones del autómata finito determinístico
- `afd.c`: Implementación del AFD con matriz de transiciones
- `Makefile`: Archivo de compilación y tareas
- `image.png`: Imagen del grafo del AFD (generado con Graphviz)
- `afd.dot`: Código Graphviz del AFD
- `test_input.txt`: Archivo de prueba con constantes enteras


## Autómata Finito Determinístico para Constantes Enteras

![Grafo del AFD](image.png)

### Matriz de transiciones:
| TT | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | x,X | [a-fA-F] |
|----|---|---|---|---|---|---|---|---|---|---|-----|----------|
|q0- |q2 |q1 |q1 |q1 |q1 |q1 |q1 |q1 |q1 |q1 |q6   |q6        |
|q1+ |q1 |q1 |q1 |q1 |q1 |q1 |q1 |q1 |q1 |q1 |q6   |q6        |
|q2+ |q3 |q3 |q3 |q3 |q3 |q3 |q3 |q3 |q6 |q6 |q4   |q6        |
|q3+ |q3 |q3 |q3 |q3 |q3 |q3 |q3 |q3 |q6 |q6 |q6   |q6        |
|q4  |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q6   |q5        |
|q5+ |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q5 |q6   |q5        |
|q6  |q6 |q6 |q6 |q6 |q6 |q6 |q6 |q6 |q6 |q6 |q6   |q6        |

Q={q0,q1,q2,q3,q4,q5,q6}

Σ={0,1,2,3,4,5,6,7,8,9,x,X,a,A,b,B,c,C,d,D,e,E,f,F}

q0=q0

F⊆Q={q1,q2,q3,q5}

## Conclusión

Durante el desarrollo de este trabajo pudimos aplicar los conceptos teóricos de autómatas finitos en un problema real del análisis léxico. El AFD diseñado reconoce correctamente las constantes enteras de C, incluyendo los casos especiales como números octales que empiezan con 0 y hexadecimales con prefijo 0x.

La implementación con matriz de transiciones resultó ser una forma clara y eficiente de representar el comportamiento del autómata. El estado de rechazo (q6) nos permite manejar cualquier entrada inválida de manera consistente.

El programa funciona correctamente con los casos de prueba, validando tanto constantes válidas como rechazando las incorrectas según las reglas del lenguaje C.
