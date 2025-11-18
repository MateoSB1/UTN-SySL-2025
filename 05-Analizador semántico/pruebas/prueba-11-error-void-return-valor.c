// Prueba 11: Error semántico - función void no debe retornar valor
// Resultado esperado: Error semántico

void imprimir()
{
    return 5; // ERROR: función void retorna valor
}

int main()
{
    imprimir();
    return 0;
}
