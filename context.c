#include "context.h"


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
pile* add_id(pile* p,char *id,int classe,char * type_id,int complement) // ajoute un nouveau symbole dans la table au sommet de la pile 
{
    table* t=malloc(sizeof(table));
    t->classe=classe;
    t->complement=complement;
    strcpy(t->id,id);
    strcpy(t->type_id,type_id);
    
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

int size_pile(pile* p)
{
    int t=0;

    while(p!=NULL)
    {
        t++;
        p=p->suivant;
    }

    return t;
}

int size_table(table* t)
{
    int p=0;

    while(t!=NULL)
    {
        p++;
        t=t->suivant;
    }

    return p;
}

void affiche_table(pile* p)
{
    int b=1;
   
    pile* p1=p;
    table* temp;

    while (p1!=NULL)
    {
        printf(" ##################### TABLE %d######################\n",b);
       
        temp=p1->contex;
        while (temp!=NULL)
        {
             printf("adresse:%d ; name:%s ; classe:%d ; type_id: %s ; complement:%d\n",temp->adresse,temp->id,temp->classe,temp->type_id,temp->complement);
          
            temp=temp->suivant;
        }
        printf("\n");
        p1=p1->suivant;
        b++;
    }
    
}
/*
int main()
{

    pile* p=NULL;
    p=pushctx(p);
    p=add_id(p,"variable1",1,"char",0);
    p=add_id(p,"variable2",1,"char",0);
    p=add_id(p,"variable3",1,"char",0);
    p=add_id(p,"variable4",1,"char",0);

   
    p=pushctx(p);
    p=add_id(p,"v1",1,"char",0);
    p=add_id(p,"v2",1,"char",0);
    p=add_id(p,"v3",1,"char",0);
    p=add_id(p,"v4",1,"char",0);

   affiche_table(p);
    p=pushctx(p);
    p=add_id(p,"va1",1,"char",0);
    p=add_id(p,"va2",1,"char",0);
    p=add_id(p,"va3",1,"char",0);
    p=add_id(p,"va4",1,"char",0);

    
    printf("size =%d:\n",size_pile(p));
    //affiche_table(p->contex);

   
    affiche_table(p);

    return 0;
}*/