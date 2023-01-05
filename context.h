#ifndef CONTEXT_H
#define CONTEXT_H

#include <stdlib.h>
#include <stdio.h>
#include <string.h>


#define LOCAL_id 1
#define GLOBAL_id 2
typedef struct table
{
    char id[20];
    int classe;
    char type_id[20];
    int adresse;
    int complement; /* taille des tableaux, nb de param des fct */
    struct table* suivant;
    
}table;


typedef struct pile
{
    table* contex;
    struct pile* suivant;
} pile;


pile* pushctx(pile* pile);// empile une table de symbole
pile* popctx(pile* pile);// depile une table de symbole
table* currentctx(pile* p); //retourne le sommet de la pile
pile* add_id(pile* p,char *id,int classe,char * type_id,int complement); // ajoute un nouveau symbole dans la table au sommet de la pile 
pile * lookup(char* id,pile* p);


int size_table(table* t);
int size_pile(pile* p);
void affiche_table(pile* p);

#endif