# ====================================================================
# 🧠 Makefile — Analizador Semántico (Flex + Bison)
# TP #5 - Sintaxis y Semántica de los Lenguajes
# ====================================================================

# -----------------------------
# CONFIGURACIÓN
# -----------------------------
CC              := gcc
CFLAGS          := -Wall -Wextra
FLEX            := flex
BISON           := bison
BISON_FLAGS     := -d -v

EXECUTABLE      := analizador
PRUEBAS_DIR     := pruebas

SCANNER         := scanner.l
PARSER          := parser.y
SYMBOL_TABLE_C  := symbol_table.c
SYMBOL_TABLE_H  := symbol_table.h

LEX_OUTPUT      := lex.yy.c
PARSER_OUTPUT_C := parser.tab.c
PARSER_OUTPUT_H := parser.tab.h
PARSER_VERBOSE  := parser.output

OBJS := lex.yy.o parser.tab.o symbol_table.o

# -----------------------------
# COLORES Y ESTILOS
# -----------------------------
GREEN  := \033[1;32m
RED    := \033[1;31m
BLUE   := \033[1;34m
YELLOW := \033[1;33m
CYAN   := \033[1;36m
RESET  := \033[0m
BOLD   := \033[1m

# -----------------------------
# OBJETIVO POR DEFECTO
# -----------------------------
.PHONY: all clean test test-validos test-errores help info
all: $(EXECUTABLE)

# -----------------------------
# COMPILACIÓN DEL EJECUTABLE
# -----------------------------
$(EXECUTABLE): $(OBJS)
	@echo "$(BLUE)🔨 Enlazando ejecutable...$(RESET)"
	$(CC) $(CFLAGS) $(OBJS) -o $@
	@echo "$(GREEN)✅ Analizador compilado exitosamente: ./$(EXECUTABLE)$(RESET)\n"

# -----------------------------
# COMPILACIÓN DE OBJETOS
# -----------------------------
lex.yy.o: $(LEX_OUTPUT) $(PARSER_OUTPUT_H)
	@echo "$(CYAN)📝 Compilando lexer...$(RESET)"
	$(CC) $(CFLAGS) -c $(LEX_OUTPUT)

parser.tab.o: $(PARSER_OUTPUT_C)
	@echo "$(CYAN)📝 Compilando parser...$(RESET)"
	$(CC) $(CFLAGS) -c $(PARSER_OUTPUT_C)

symbol_table.o: $(SYMBOL_TABLE_C) $(SYMBOL_TABLE_H)
	@echo "$(CYAN)📝 Compilando tabla de símbolos...$(RESET)"
	$(CC) $(CFLAGS) -c $(SYMBOL_TABLE_C)

# -----------------------------
# GENERACIÓN DE CÓDIGO (Flex y Bison)
# -----------------------------
$(LEX_OUTPUT): $(SCANNER)
	@echo "$(YELLOW)⚙️  Generando lexer con Flex...$(RESET)"
	$(FLEX) $<

$(PARSER_OUTPUT_C) $(PARSER_OUTPUT_H): $(PARSER)
	@echo "$(YELLOW)⚙️  Generando parser con Bison...$(RESET)"
	$(BISON) $(BISON_FLAGS) $<

# -----------------------------
# PRUEBAS
# -----------------------------
define ejecutar_pruebas
	@echo ""
	@echo "$(BOLD)📂 Ejecutando pruebas en '$(1)'...$(RESET)\n"
	@if [ -d "$(PRUEBAS_DIR)" ]; then \
		shopt -s nullglob; \
		total=0; passed=0; failed=0; \
		for file in $(PRUEBAS_DIR)/$(1); do \
			total=$$((total+1)); \
			echo "$(BLUE)📄 Probando: $$file$(RESET)"; \
			if ./$(EXECUTABLE) "$$file"; then \
				echo "$(GREEN)✔ OK$(RESET)\n"; \
				passed=$$((passed+1)); \
			else \
				echo "$(RED)✖ Falló$(RESET)\n"; \
				failed=$$((failed+1)); \
			fi; \
		done; \
		echo "$(BOLD)📊 Resultado:$(RESET) $$passed pasaron / $$failed fallaron (de $$total)\n"; \
	else \
		echo "$(RED)❌ ERROR: No existe la carpeta $(PRUEBAS_DIR)/$(RESET)"; \
		echo "   Crea la carpeta con: mkdir $(PRUEBAS_DIR)"; \
		exit 1; \
	fi
endef

test: $(EXECUTABLE)
	$(call ejecutar_pruebas,*.c)

test-validos: $(EXECUTABLE)
	$(call ejecutar_pruebas,*valido*.c)

test-errores: $(EXECUTABLE)
	$(call ejecutar_pruebas,*error*.c)

# -----------------------------
# LIMPIEZA
# -----------------------------
clean:
	@echo "$(YELLOW)🧹 Limpiando archivos generados...$(RESET)"
	rm -f $(LEX_OUTPUT) $(PARSER_OUTPUT_C) $(PARSER_OUTPUT_H) $(PARSER_VERBOSE)
	rm -f $(OBJS) $(EXECUTABLE)
	@echo "$(GREEN)✅ Archivos de compilación eliminados.$(RESET)"

# -----------------------------
# AYUDA
# -----------------------------
help:
	@echo ""
	@echo "$(BOLD)📚 COMANDOS DISPONIBLES$(RESET)"
	@echo ""
	@echo "  make                → Compila el analizador"
	@echo "  make clean          → Limpia archivos generados"
	@echo "  make test           → Ejecuta todas las pruebas"
	@echo "  make test-validos   → Ejecuta solo pruebas válidas"
	@echo "  make test-errores   → Ejecuta solo pruebas con errores"
	@echo "  make info           → Muestra información del proyecto"
	@echo "  ./analizador <archivo.c> → Ejecuta el analizador manualmente"
	@echo ""

# -----------------------------
# INFORMACIÓN DEL PROYECTO
# -----------------------------
info:
	@echo ""
	@echo "$(BOLD)ℹ️  INFORMACIÓN DEL PROYECTO$(RESET)"
	@echo ""
	@echo "  Proyecto:   Analizador Léxico, Sintáctico y Semántico"
	@echo "  TP:         #5 - Análisis Semántico"
	@echo "  Lenguaje:   Subconjunto de C"
	@echo "  Herramientas: Flex + Bison + GCC"
	@echo ""
	@echo "$(BOLD)Validaciones semánticas:$(RESET)"
	@echo "  ✓ Doble declaración"
	@echo "  ✓ Variables o funciones no declaradas"
	@echo "  ✓ Tipos incompatibles y errores de parámetros"
	@echo "  ✓ Uso incorrecto de operadores"
	@echo ""
	@echo "$(BOLD)Estructura:$(RESET)"
	@echo "  - scanner.l        → Analizador léxico"
	@echo "  - parser.y         → Analizador sintáctico/semántico"
	@echo "  - symbol_table.*   → Tabla de símbolos"
	@echo "  - pruebas/         → Casos de prueba"
	@echo ""

# -----------------------------
# DEPENDENCIAS Y POLÍTICAS
# -----------------------------
.SECONDARY: $(LEX_OUTPUT) $(PARSER_OUTPUT_C) $(PARSER_OUTPUT_H)
