# Makefile para Analizador Sintáctico (Flex + Bison)

DEBUG ?= 0

.PHONY: all clean test help

.SECONDARY: lex.yy.c parser.tab.c parser.tab.h lex.yy.o parser.tab.o $(DEBUG_STAMP)

all: analizador_sintactico

analizador_sintactico: lex.yy.o parser.tab.o
	gcc lex.yy.o parser.tab.o -o analizador_sintactico -ll

lex.yy.o: lex.yy.c parser.tab.h
	gcc -c lex.yy.c

parser.tab.o: parser.tab.c
	gcc -c parser.tab.c

lex.yy.c: scanner.l
	flex scanner.l

DEBUG_STAMP := .debug_$(DEBUG)

parser.tab.c parser.tab.h: parser.y $(DEBUG_STAMP)
ifneq ($(DEBUG),0)
	bison --debug -d parser.y
else
	bison -d parser.y
endif

$(DEBUG_STAMP):
	rm -f .debug_*
	touch $@

# Test con archivos de prueba (solo archivos prueba*.c)
test: analizador_sintactico
	@echo "Probando analizador con archivos prueba*.c..."
	@for file in prueba*.c; do \
		if [ -f "$$file" ]; then \
			echo "Probando $$file:"; \
			./analizador_sintactico "$$file" || true; \
			echo ""; \
		fi; \
	done

# Ayuda básica
help:
	@echo "Comandos disponibles:"
	@echo "  make         - Compilar el analizador sintáctico"
	@echo "  make test    - Probar con todos los archivos prueba*.c"
	@echo "  make clean   - Limpiar archivos generados"
	@echo "  make DEBUG=1 - Compilar con debug de Bison habilitado"

clean:
	rm -f analizador_sintactico lex.yy.c lex.yy.o parser.tab.c parser.tab.o parser.tab.h parser.output .debug_*