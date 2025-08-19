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
    - **GitHub:** [Usuario_GitHub](Link_Usuario_GitHubz)
    - **Legajo:** _[completar]_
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

## Hipótesis de trabajo

---

## Contenido de la carpeta
- `readme.md`: integrantes y consigna.
- `main.h`: 
- `main.c`: 
- `Makefile`: 
- `image.png`: 
- `adf.dot`:


## Grafo del Autómata Finito Determinístico

![alt text](image.png)

---
# Tareas

## Preguntas

## Conclusión:
