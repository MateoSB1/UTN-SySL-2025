int a;
int b;
int c;

int multiplicar(int x, int y);

int multiplicar(int x, int y) {
    return x * y;
}

int main() {
    a = 5;
    b = 3;
    
    c = a + b;
    c = a - b;
    c = a * b;
    c = a / b;
    
    if (a == 5 && b < 10) {
        c = 100;
    }
    
    for (a = 0; a < 5; a = a + 1) {
        b = b + 2;
    }
    
    c = multiplicar(a, b);
    
    return 0;
}