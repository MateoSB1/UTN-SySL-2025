# Makefile para Analizador Semántico (Flex + Bison)

.PHONY: all clean test help

# Compilación del analizador
all: analizador

analizador: lex.yy.o parser.tab.o symbol_table.o
	gcc lex.yy.o parser.tab.o symbol_table.o -o analizador
	@echo "✓ Analizador compilado exitosamente"

lex.yy.o: lex.yy.c parser.tab.h
	gcc -c lex.yy.c
	@echo "✓ Lexer compilado"

parser.tab.o: parser.tab.c
	gcc -c parser.tab.c
	@echo "✓ Parser compilado"

symbol_table.o: symbol_table.c symbol_table.h
	gcc -c symbol_table.c
	@echo "✓ Tabla de símbolos compilada"

lex.yy.c: scanner.l
	flex scanner.l
	@echo "✓ Lexer generado con Flex"

parser.tab.c parser.tab.h: parser.y
	bison -d -v parser.y
	@echo "✓ Parser generado con Bison"

# Test con archivos de la carpeta pruebas/
test: analizador
	@if [ -d "pruebas" ]; then \
		echo "=============================================="; \
		echo "Probando archivos en carpeta pruebas/"; \
		echo "=============================================="; \
		echo ""; \
		for file in pruebas/*.c; do \
			if [ -f "$$file" ]; then \
				echo "----------------------------------------"; \
				echo "Probando: $$file"; \
				echo "----------------------------------------"; \
				./analizador "$$file" || true; \
				echo ""; \
			fi; \
		done; \
	else \
		echo "ERROR: No existe la carpeta pruebas/"; \
		exit 1; \
	fi

# Ayuda
help:
	@echo "=========================================="
	@echo "Comandos disponibles:"
	@echo "=========================================="
	@echo ""
	@echo "  make              - Compilar el analizador"
	@echo "  make test         - Probar con archivos en pruebas/"
	@echo "  make clean        - Limpiar archivos generados"
	@echo ""

# Limpieza
clean:
	rm -f analizador lex.yy.c lex.yy.o parser.tab.c parser.tab.o parser.tab.h parser.output symbol_table.o
	@echo "✓ Archivos de compilación eliminados"
