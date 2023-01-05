#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "context.h"

extern char *newtemp();
extern struct quad * globalcode;
extern pile * p;
extern int yylex();
extern int yyparse();

int main()
{
   
   
    int r = yyparse();
    printf("->%d\n", r);
    affiche_table(p);

    return r;
}

