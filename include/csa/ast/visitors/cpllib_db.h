#ifndef AST_VISITORS_CCClib_DB_H_
#define AST_VISITORS_CCClib_DB_H_

#include <std/map.h>
#include <std/str.h>

typedef struct {
    char*  name;
    char** headers; /* NULL-terminated list of declaring headers */
} CCClib_symbol_t;

CCClib_symbol_t* CCClib_DB_find(string_t* name);

#endif
