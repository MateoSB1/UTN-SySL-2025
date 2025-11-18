// Prueba 10: Error semántico - tipo de retorno incompatible
// Resultado esperado: Error semántico

int suma(int a, int b)
{
    return 3.14; // ERROR: retorna float, esperaba int
}

int main()
{
    int resultado = suma(5, 10);
    return 0;
}
