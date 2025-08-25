CC := gcc

.PHONY: clean test

# Compilar el programa
all: afd_program

afd_program: main.o afd.o
	$(CC) main.o afd.o -o afd_program

main.o: main.c main.h afd.h
	$(CC) -c main.c

afd.o: afd.c afd.h
	$(CC) -c afd.c

# Tarea que ejecuta el programa con archivo de prueba
test: afd_program
	./afd_program test_input.txt

clean:
	rm -f *.o afd_program