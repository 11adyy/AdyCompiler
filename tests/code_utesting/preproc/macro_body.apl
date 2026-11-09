#define for(init, cond, step) { init; while cond; { __BODY__; step; } }
#define BLOCK __BODY__
#define TWICE() __BODY__ __BODY__
#define LITERAL() "__BODY__" + x__BODY__ + __BODY__x + '__BODY__'
#define VALUE 9
for (i32 a = 0, a < 10, a += 1) {
    i32 b = VALUE;
    if (b) { "}"; '{'; "escaped \" }"; }
    : } ignored { :
}
i32 line = __LINE__;
BLOCK { i32 c = VALUE; } tail;
TWICE() { VALUE; }
LITERAL();
BLOCK

{
    BLOCK { VALUE; }
} tail;
for (; , 1, ;) {}

:/ OUTPUT
#line 0 "{X}.apl"
#line 1 "{X}.apl"
#line 2 "{X}.apl"
#line 3 "{X}.apl"
#line 4 "{X}.apl"
#line 5 "{X}.apl"
{ i32 a = 0; while a < 10; { {
    i32 b = 9;
    if (b) { "}"; '{'; "escaped \" }"; }

}; a += 1; } }
i32 line = 11;
{ i32 c = 9; } tail;
{ 9; } { 9; }
"__BODY__" + x__BODY__ + __BODY__x + '__BODY__';
{
    { 9; }
} tail;
{ ;; while 1; { {}; ;; } }
/:
