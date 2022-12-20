#ifndef QUADOP_H
#define QUADOP_H

#include <stdlib.h>
#include <stdio.h>

#define ADD 1
#define MULT 2
#define MOINS 3
#defien DIV  4

#deifne IFEQ 6
#deifne IFNE 7
#deifne IFGT 8
#deifne IFGE 9
#deifne IFLT 10
#deifne IFLE 11
#deifne IFDIFF 12
#deifne IFAFEC 13
#deifne GOTO 16




enum quadop_kind{
    QO_ADDR,QO_CST,QO_NAME,QO_EMPTY,QO_UNKN
};

struct quadop
{ 
    enum quadop_kind kind;
    union{
        int cst;
        char* name;
        size_t addr;
    } U;

};







enum quad_kind
{
    Q_ADD,Q_MULT,Q_MOINS, Q_DIV,Q_MOD,
    Q_IFEQ,Q_IFNE,Q_IFGT,Q_IFGE,Q_IFLT,Q_IFLE,Q_IFDIFF,Q_IFAFEC,
    Q_GOTO,

};


struct quad
{
    enum quad_kind kind;
    struct quadop q1,q2,result;  
};



struct addrcell
{
    size_t addr;
    struct addrcell * next;
    
};


struct quad quad_make(int flag, struct quadop o1,struct  quadop o2, struct quadop o3);
struct addrcell* crelist(size_t adresse);
struct addrcell *concat( struct addrcell* liste1,struct addrcell* liste2);
struct addrcell* complete(struct addrcell*liste, size_t adresse);


enum quad_kind choice_quad_kind(int flag);
struct quad quad_ARITHM(char aritm);
struct quad_kind quad_LOGI(char* logi);
struct quad_kind quad_GOTO(char* go_to);



struct quadop quadop_cst(int v);
struct quadop quadop_name(char* name);
struct quadop quadop_addr(size_t ad);


char* newtemp();


#endif