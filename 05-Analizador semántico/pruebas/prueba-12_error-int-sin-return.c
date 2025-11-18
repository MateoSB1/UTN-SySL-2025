// Prueba 12: Error semántico - función int sin return
// Resultado esperado: Error semántico

int obtenerValor()
{
    int x = 10;
    return; // ERROR: return vacío en función que debe retornar int
}

int main()
{
    int y = obtenerValor();
    return 0;
}
