/* Prueba 01: Programa válido con declaraciones y uso correcto */

int x;
float y;

int suma(int a, int b)
{
    int resultado;
    resultado = a + b;
    return resultado;
}

float multiplicar(float a, float b)
{
    return a * b;
}

int main()
{
    int z;
    float w;

    x = 10;
    y = 3.14;
    z = suma(5, 3);
    w = multiplicar(2.5, 4.0);

    return 0;
}
