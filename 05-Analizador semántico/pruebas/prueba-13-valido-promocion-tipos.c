// Prueba 13: Válido - promoción de tipos compatible (int -> float)
// Resultado esperado: OK (sin errores)

float obtenerPromedio()
{
    return 10; // OK: int se puede convertir a float
}

double obtenerPi()
{
    return 3.14; // OK: float literal compatible con double
}

int main()
{
    float promedio = obtenerPromedio();
    double pi = obtenerPi();
    return 0;
}
