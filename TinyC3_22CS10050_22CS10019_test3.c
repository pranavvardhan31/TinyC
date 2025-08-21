// covering conditional statements (also containing boolean expressions)

int main() {
    int x = 5, y = 0, z = 2;
    int a, b, c;

    if (x > 0) {
        y = 10;
        if (y < 15) {
            y += 5;
        } else {
            y -= 5;
        }
    } else {
        y = 20;
    }

    if (z == 2 || x >= 3 && y <= 4) {
        y = x > 10 ? 10 : 20;
    }


    if (x < 10 && y >= 20) {
        c = x + y;
    } else if (x >= 10 || y < 20) {
        c = x - y;
    } else {
        c = 0;
    }
    return 0;
}
