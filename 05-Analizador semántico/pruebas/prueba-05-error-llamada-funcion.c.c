int suma(int a, int b) {
    return a + b;
}

int main() {
    int x;
    float y;
    int z;
    
    x = 10;
    y = 3.14;
    
    z = suma(x, y);
    
    z = suma(1, 2, 3);
    
    z = suma(5);
    
    return 0;
}