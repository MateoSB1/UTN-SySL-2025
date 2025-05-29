CC := gcc

.PHONY: clean Ambostests TestDinamico TestEstatico

Ambostests:
	$(MAKE) TestDinamico
	$(MAKE) TestEstatico

TestDinamico: StackModuleLinkedDynamic.c StackModuleTest.o StackModule.h
	$(CC) -c StackModuleLinkedDynamic.c
	$(CC) StackModuleLinkedDynamic.o StackModuleTest.o -o testDynamic.exe

TestEstatico: StackModuleContiguousStatic.c StackModuleTest.o StackModule.h
	$(CC) -c StackModuleContiguousStatic.c
	$(CC) StackModuleContiguousStatic.o StackModuleTest.o -o testStatic.exe

StackModuleTest.o : StackModuleTest.c StackModule.h	
	$(CC) -c StackModuleTest.c

clean:
	del /Q StackModuleTest.o StackModuleContiguousStatic.o StackModuleLinkedDynamic.o testDynamic.exe testStatic.exe
