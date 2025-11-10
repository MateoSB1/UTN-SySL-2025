int globalX;
float globalY;

int suma(int a, int b) {
    int resultado;
    resultado = a + b;
    return resultado;
}

float multiplicar(float x, float y) {
    return x * y;
}

int calcular(int base, int exponente) {
    int resultado;
    int i;
    resultado = 1;
    
    for (i = 0; i < exponente; i = i + 1) {
        resultado = resultado * base;
    }
    
    return resultado;
}

int main() {
    int x;
    int y;
    int z;
    float w;
    float result;
    
    x = 10;
    y = 20;
    z = suma(x, y);
    
    w = 3.14;
    result = multiplicar(w, 2.0);
    
    if (x > y) {
        z = x + y;
    } else {
        z = x - y;
    }
    
    while (x > 0) {
        x = x - 1;
        y = y + 2;
    }
    
    do {
        z = z + 1;
    } while (z < 100);
    
    globalX = calcular(2, 8);
    globalY = result + w;
    
    return 0;
}