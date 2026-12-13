start() {
    printf(1);
    malloc(1);
    exit;
}

:/ OUTPUT
[WARNING] Unknown function 'malloc'. It may be declared in <stdlib_h.apl>; add '#include <stdlib_h.apl>'.
    at: 3:12
3 | (malloc)(1);
  |  ^^^^^^
[WARNING] Unknown function 'printf'. It may be declared in <stdio_h.apl>; add '#include <stdio_h.apl>'.
    at: 2:12
2 | (printf)(1);
  |  ^^^^^^
/: