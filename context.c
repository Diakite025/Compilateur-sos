#include "context.h"

pile* new_pile()
{
    return NULL;
}

pile* pushctx(pile* p)// empile une table de symbole vide
{
    
    pile* new=malloc(sizeof(pile));

    new->contex=NULL;
    new->suivant=p;
    return new;
    

}
pile* popctx(pile* p)// depile une table de symbole
{
    pile* temp=p->suivant;
    free(p->contex);
    free(p);
    return temp;
}
table* currentctx(pile* p) //retourne le sommet de la pile
{
    return p->contex;
}
pile* add_id(pile* p,char *id,int classe,char * type,int complement) // ajoute un nouveau symbole dans la table au sommet de la pile 
{
    table* t=malloc(sizeof(table));
    t->classe=classe;
    t->complement=complement;
    t->id=id;
    t->type=type;
    
    if(p->contex==NULL)
    {
        t->adresse=0;
    }
    else
    {
        t->adresse=p->contex->adresse+1;
    }

    t->suivant=p->contex;
    p->contex=t;

    return p;
}
pile * lookup(char* id,pile* p)
{
    pile* p1=p;
    table* temp;

    while (p1!=NULL)
    {
        temp=p1->contex;
        while (temp!=NULL)
        {
            if(strcmp(temp->id,id)==0)
                return p1;
            temp=temp->suivant;
        }
        p1=p1->suivant;
    }

    return NULL;
}