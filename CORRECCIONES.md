TP 1: Aprobado (bueno)

Correcciones

- en el makefile debería generar los objetos de las implementaciones de la libreria de stack por separado y luego cargar una u otra dependendiendo del ejecutable final que se busca
- no es necesario invocar make dentro del makefile para correr otra regla, directamente puede hacer `Ambostests: TestDinamico TestEstatico` (los pongo como dependencias de la regla)
- En el array los punteros podrian ser directamente ints (posiciones del array)
- En el readme podría tener una sección que explique como buildear y como correr la aplicación

TP 2: Aprobado (Excelente)

TP 3: Aprobado (muy bueno)

Correcciones:
- Para el caso de los operadores (y mas en particular los que tienen más de 1 caracter), es probable que tengan que separarlos en ER diferentes para que les sirva luego en la BNF.
- Para el caso de los tipos de datos, va a convenir ponerlos todos juntos en una única ER (un único token)
- No deberían estar las ER que buscan Errores léxicos, el único error léxico que debería dar es cuando no se usan caracteres válidos, luego el problema se terminará delegando al analizador sintáctico

TODOS LOS TPs APROBADOS!