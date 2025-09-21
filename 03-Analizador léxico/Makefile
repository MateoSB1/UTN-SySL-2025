CC = gcc
FLEX = flex
EXECUTABLE = analizador
TEST_FILES = prueba1.c prueba2.c prueba3.c prueba4.c prueba5.c prueba6.c

all: $(EXECUTABLE)

$(EXECUTABLE): scanner.l
	$(FLEX) scanner.l
	$(CC) lex.yy.c -o $(EXECUTABLE)

test: $(EXECUTABLE)
	@for file in $(TEST_FILES); do \
		if [ -f $$file ]; then \
			echo "--- Probando $$file ---"; \
			./$(EXECUTABLE) $$file; \
			echo ""; \
		fi; \
	done

clean:
	rm -f lex.yy.c $(EXECUTABLE)

.PHONY: all test clean