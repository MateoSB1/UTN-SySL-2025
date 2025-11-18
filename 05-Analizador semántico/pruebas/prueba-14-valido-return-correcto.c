// Prueba 14: Válido - funciones con return del tipo correcto
// Resultado esperado: OK (sin errores)

int suma(int a, int b)
{
    return a + b; // OK: int + int = int
}

void saludar()
{
    return; // OK: void sin valor
}

float multiplicar(float x, float y)
{
    return x * y; // OK: float * float = float
}

int main()
{
    int resultado = suma(5, 10);
    saludar();
    float producto = multiplicar(3.14, 2.0);
    return 0; // OK: main retorna int
}
