// covering basic expressions, arithmetic operators


int main() {
    int x = 120;
    int y = 17;
    int sum, diff, prod, div, rem;
    float d = 2.3; 
    int s, w[10]; 
    float z[2][2]; 
    int a = 4, *p, b; 
    char c; 

    p = &x; 
    *p += 10; 

    ++x; 
    x++; 
    y--; 
    --y;
    y = !x - 12; 
    x = y >> 3; 
    x = y << 3;
    sum = *p + y; 
    diff = *p - y;
    prod = *p * y;
    div = *p / y;
    rem = *p % y;


    float d = 2.3; 

    return 0;
}
