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


struct quadop * quadop_cst(int v){
    struct quadop* qo;
    qo->kind=QO_CST;
    qo->U.cst=v;
    return qo;
};

struct quadop* quadop_addr(size_t ad){
    struct quadop * qo;
    qo->kind=QO_ADDR;
    qo->U.addr=ad;
    return qo;
};


struct quadop * quadop_name(char* name){
    struct quadop * qo;
    qo->kind=QO_NAME;
    qo->U.name=name;
    return qo;
};

enum quad_kind choice_quad_kind(int flag){
    enum quad_kind k;
    switch (flag) {

        case ADD:
            k = Q_ADD;
            break;

        case MULT :
            k = Q_MULT;
            break;

        case MOINS :
            k = Q_MOINS;
            break;

        case DIV   :
            k = Q_DIV;
            break;

        case MOD   :
            k = Q_MOD;
            break;

        case IFEQ :
            k = Q_IFEQ;
            break;

        case IFNE :
            k = Q_IFNE;
            break;

        case IFGT :
            k = Q_IFGT;
            break;

        case IFGE :
            k = Q_IFGE;
            break;

        case IFLT :
            k = Q_IFLT;
            break;

        case IFLE:
            k = Q_IFLE;
            break;

        case IFDIFF:
            k = Q_IFDIFF;
            break;

        case TZ:
            k = Q_TZ;
            break;

        case TN:
            k = Q_TN;
            break;

        case IFAFEC :
            k = Q_IFAFEC;
            break;

        default:
            k = Q_GOTO;
           

    }
    return k;

}
struct quad quad_make(int flag, struct quadop * o1,struct  quadop* o2, struct quadop* result) {
    struct quad q;
    q.kind =choice_quad_kind(flag);
    q.q1 = o1;
    q.q2 = o2;
    q.result = result;
    return q;

}












