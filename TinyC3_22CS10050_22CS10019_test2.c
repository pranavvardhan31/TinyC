// covering function declarations and function calls

int max(int x, int y) {
    return x > y ? x : y;
}

float average(int x, int y) {
    return (x + y) / 2.0;
}

int diff(int x, int y) {
    return x > y ? x - y : y - x;
}

int randm_func(int x, int y, int d) {
    int ans = d;
    if (x > y) {
        ans += x;
    } else {
        ans *= y;
    }
    return ans;
}

int min(int x, int y) {
    return x < y ? x : y;
}

int randm_nested(int x, int y) {
    int ans = 1;
    if (x < 3) {
        ans = randm_func(x, y, 5);
    }
    return ans;
}



void demonstrateFunctions(int x, int y, int *maxResult, float *avgResult, int *diffResult, int *fibResult) {
    *maxResult = max(x, y);
    *avgResult = average(x, y);
    *diffResult = diff(x, y);
    *fibResult = fibonacci(x);
}

int main() {
    int diff_result, x, y;
    int b = 5;
    int max_result, fib_result;
    float avg_result;

    diff_result = randm_nested(10, b);
    x = 2;
    y = 3;
    b = randm_func(min(x, 3), min(5, y), 2);
    demonstrateFunctions(x, y, &max_result, &avg_result, &diff_result, &fib_result);

    return 0;
}
