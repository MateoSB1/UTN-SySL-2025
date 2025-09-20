#include <stdio.h>

int main() {
    int a, b, c;
    a = b + c * 2;
    if (a >= b && b != c || !a) {
        a += 5;
        b++;
    }
    return a << 2;
}