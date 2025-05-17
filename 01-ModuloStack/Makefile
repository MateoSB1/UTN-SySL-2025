COMPILADORES := gcc clang


CompiladorAcutal := $(firstword $(foreach bin,$(COMPILADORES),\
						$(if $(shell command -v $(bin) 2> /dev/null),$(bin))))

.PHONY: clean

Ambostests:
	$(MAKE) TestDinamico
	$(MAKE) TestEstatico

TestDinamico: StackModuleLinkedDynamic.c StackModuleTest.o StackModule.h
	$(CompiladorAcutal) -c StackModuleLinkedDynamic.c
	$(CompiladorAcutal) StackModuleLinkedDynamic.o StackModuleTest.o -o testDynamic.out

TestEstatico: StackModuleContiguousStatic.c StackModuleTest.o StackModule.h
	$(CompiladorAcutal) -c StackModuleContiguousStatic.c
	$(CompiladorAcutal) StackModuleContiguousStatic.o StackModuleTest.o -o testStatic.out
	
StackModuleTest.o : StackModuleTest.c StackModule.h	
	$(CompiladorAcutal) -c StackModuleTest.c

clean:
		rm -f StackModuleTest.o
		rm -f testDynamic.out
		rm -f testStatic.out
		rm -f StackModuleContiguousStatic.o
		rm -f StackModuleLinkedDynamic.o