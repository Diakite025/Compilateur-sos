#ifndef CONTEXT_H
#define CONTEXT_H

#include <stdlib.h>
#include <stdio.h>
#include <string>


typedef struct table
{
    char *id;
    int classe;
    char * type;
    int adresse;
    int complement; /* taille des tableaux, nb de param des fct */
    struct table* suivant;
    
}table;


typedef struct pile
{
    table* contex;
    struct pile* suivant;
} pile;


pile* new_pile();
pile* pushctx(pile* pile);// empile une table de symbole
pile* popctx(pile* pile);// depile une table de symbole
table* currentctx(pile* p); //retourne le sommet de la pile
pile* add_id(pile* p,char *id,int classe,char * type,int complement); // ajoute un nouveau symbole dans la table au sommet de la pile 
pile * lookup(char* id,pile* p);




#endif