#include"quadop.h"




struct addrcell *concat( struct addrcell* liste1,struct addrcell* liste2)
{
    if(liste1==NULL) 
        return liste2;

    else{
        liste1->next=concat(liste1->next,liste2);
        return liste1;
    }
};

struct addrcell* crelist(size_t adresse)
{
    struct addrcell* list =malloc(sizeof(struct addrcell));
    
    if(list!=NULL)
    {
        list->addr=adresse;
        list->next=NULL;
        return list;
    }
    else
    {
        printf("allocation memoire list non reusit !!!");
        exit(0);
    }
}


struct quadop quadop_cst(int v){
    struct quadop qo;
    qo.kind=QO_CST;
    qo.U.cst=v;
    return qo;
};

struct quadop quadop_addr(size_t ad){
    struct quadop qo;
    qo.kind=QO_ADDR;
    qo.U.addr=ad;
    return qo;
};


struct quadop quadop_name(char* name){
    struct quadop qo;
    qo.kind=QO_NAME;
    qo.U.name=name;
    return qo;
};

enum quad_kind choice_quad_kind(int flag){
    enum quad_kind k;
    switch (flag) {

        case ADD:
            k = Q_ADD
        case MULT :
            k = Q_MULT
        case MOINS :
            k = Q_MOINS
        case DIV   :
            k = Q_DIV
        case IFEQ :
            k = Q_IFEQ
        case IFNE :
            k = Q_IFNE
        case IFGT :
            k = Q_IFGT
        case IFGE :
            k = Q_IFGE
        case IFLT :
            k = Q_IFLT
        case IFLE:
            k = Q_IFLE
        case IFDIFF:
            k = Q_IFDIFF
        case IFAFEC :
            k = Q_IFAFEC
        case GOTO :
            k = Q_GOTO

    }
    return k;

}
struct quad quad_make(int flag, struct quadop q1,struct  quadop q2, struct quadop result) {
    struct quad q;
    q.kind =choice_quad_kind(flag)
    q.q1 = q1;
    q.result = result;
    q.kind = choice_quad_kind(flag)

    return q;

}
struct quad_kind quad_LOGI(char* logi){

}











