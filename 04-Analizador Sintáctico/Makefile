# Makefile para Analizador Sintáctico (Flex + Bison)
DEBUG ?= 0
PRUEBAS_DIR := pruebas

.PHONY: all clean test help test-all run

.SECONDARY: lex.yy.c parser.tab.c parser.tab.h lex.yy.o parser.tab.o $(DEBUG_STAMP)

# Lista de archivos que NO son pruebas
NON_TEST_FILES := Makefile scanner.l parser.y readme.md

# Compilación del analizador
all: analizador

analizador: lex.yy.o parser.tab.o
	gcc lex.yy.o parser.tab.o -o analizador -lfl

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

# Test con archivos de la carpeta pruebas/
test: analizador
	@if [ -d "$(PRUEBAS_DIR)" ]; then \
		echo "=============================================="; \
		echo "Probando archivos en carpeta $(PRUEBAS_DIR)/"; \
		echo "=============================================="; \
		echo ""; \
		for file in $(PRUEBAS_DIR)/*.c; do \
			if [ -f "$$file" ]; then \
				echo "----------------------------------------"; \
				echo "Probando: $$file"; \
				echo "----------------------------------------"; \
				./analizador "$$file" || true; \
				echo ""; \
			fi; \
		done; \
	else \
		echo "ERROR: No existe la carpeta $(PRUEBAS_DIR)/"; \
		echo "Crea la carpeta con: mkdir $(PRUEBAS_DIR)"; \
		exit 1; \
	fi

# Test con todos los archivos .c (carpeta actual y pruebas/)
test-all: analizador
	@echo "=============================================="; \
	echo "Probando TODOS los archivos .c encontrados"; \
	echo "=============================================="; \
	echo ""; \
	if [ -d "$(PRUEBAS_DIR)" ]; then \
		for file in $(PRUEBAS_DIR)/*.c *.c; do \
			if [ -f "$$file" ]; then \
				echo "----------------------------------------"; \
				echo "Probando: $$file"; \
				echo "----------------------------------------"; \
				./analizador "$$file" || true; \
				echo ""; \
			fi; \
		done; \
	else \
		for file in *.c; do \
			if [ -f "$$file" ]; then \
				echo "----------------------------------------"; \
				echo "Probando: $$file"; \
				echo "----------------------------------------"; \
				./analizador "$$file" || true; \
				echo ""; \
			fi; \
		done; \
	fi

# Regla para ejecutar pruebas individuales
# Uso: make run FILE=prueba-01.c
run: analizador
	@if [ -z "$(FILE)" ]; then \
		echo "ERROR: Debes especificar un archivo con FILE="; \
		echo "Ejemplo: make run FILE=prueba-01.c"; \
		exit 1; \
	fi; \
	if [ -f "$(FILE)" ]; then \
		echo "=============================================="; \
		echo "Ejecutando prueba: $(FILE)"; \
		echo "=============================================="; \
		echo ""; \
		./analizador "$(FILE)"; \
	elif [ -f "$(PRUEBAS_DIR)/$(FILE)" ]; then \
		echo "=============================================="; \
		echo "Ejecutando prueba: $(PRUEBAS_DIR)/$(FILE)"; \
		echo "=============================================="; \
		echo ""; \
		./analizador "$(PRUEBAS_DIR)/$(FILE)"; \
	else \
		echo "ERROR: No se encuentra el archivo '$(FILE)'"; \
		echo "Tampoco existe en: $(PRUEBAS_DIR)/$(FILE)"; \
		exit 1; \
	fi

# Ayuda
help:
	@echo "=========================================="
	@echo "Comandos disponibles:"
	@echo "=========================================="
	@echo ""
	@echo "Compilación:"
	@echo "  make              - Compilar el analizador sintáctico"
	@echo "  make DEBUG=1      - Compilar con debug de Bison habilitado"
	@echo ""
	@echo "Pruebas:"
	@echo "  make test              - Probar con todos los archivos en $(PRUEBAS_DIR)/"
	@echo "  make test-all          - Probar con TODOS los .c (actual + $(PRUEBAS_DIR)/)"
	@echo "  make run FILE=<arch>   - Ejecutar una prueba específica"
	@echo ""
	@echo "Ejemplos:"
	@echo "  make run FILE=prueba-01.c              - Busca en carpeta actual y $(PRUEBAS_DIR)/"
	@echo ""
	@echo "Limpieza:"
	@echo "  make clean        - Limpiar archivos generados"
	@echo ""

# Limpieza
clean:
	rm -f analizador lex.yy.c lex.yy.o parser.tab.c parser.tab.o parser.tab.h parser.output .debug_*
	@echo "Archivos de compilación eliminados."