int x;
int y;

int sumar(int a, int b) {
    int resultado;
    resultado = a + b;
    return resultado;
}

int main() {
    x = 10;
    y = 5;
    
    if (x > y) {
        x = x + 1;
    } else {
        y = y + 1;
    }
    
    while (x > 0) {
        x = x - 1;
    }
    
    y = sumar(x, y);
    
    return 0;
}