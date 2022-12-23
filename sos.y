%{
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "quadop.h"
extern int yylex ();
extern void yyerror (const char * msg);

struct quad * globalcode=NULL;
size_t nextquad=0;
int nextemp=0;

char* newtemp()
{
	char* t=malloc(sizeof(char)*2); 
    strcpy(t,"t");
    char text[20];
	sprintf(text, "%d", nextemp);   
	strcat(t,text);

	nextemp++;
	return t;
}
void gencode(struct quad q)
{
    if(nextquad%16==0)
    {
        size_t n=nextquad+16;
        globalcode=realloc(globalcode,n);

    }

    globalcode[nextquad++]=q;
}


struct addrcell* complete(struct addrcell*liste, size_t adresse)
{
    while(liste!=NULL)
    {
        globalcode[liste->addr].result=quadop_addr(adresse);
		liste=liste->next;
    }
}


%}

%union {
	int cst;
	char* name;
	size_t addr;
	struct {struct quadop result;}exprval;
	struct {
		struct addrcell * truelist;
	   	struct addrcell * falselist;
	   }tf;
	
};

%type <exprval> somme_entiere produit_entier operande_entier operande concatenation 
%type <tf> test_instruction  test_bloc test_expr test_expr2 test_expr3
%type <addr> M

%token ';'  '?' double_virgule
%token  '|' '$' '!'
%token tiret_o tiret_a tiret_n tiret_z
%token ne eq gt ge lt le
%token '+' '-' '*' '/' '%' diff '='
%token IF THEN FOR DO DONE in WHILE UNTIL CASE ESAC Echo READ RETURN EXIT LOCAL ELIF
ELSE FI DECLARE TEST expr
%token '[' ']' '(' ')'  '{' '}'
%token <name> id
%token <cst> entier 
%token chaine





%start programme

%%

programme: 		liste_instructions;

liste_instructions :	liste_instructions ';' instruction
			| instruction ;
instruction : 		id '=' concatenation
			| id '[' operande_entier ']' '='  concatenation
			| DECLARE id '[' entier ']'
			| IF test_bloc THEN liste_instructions else_part FI
			| FOR id DO liste_instructions DONE
			| FOR id in liste_operandes DO liste_instructions DONE
			| WHILE test_bloc DO liste_instructions DONE
			| UNTIL test_bloc DO liste_instructions DONE
			| CASE operande in liste_cas ESAC
			| Echo liste_operandes
			| READ   id | READ id '[' operande_entier ']'
			| declaration_de_fonction
			| appel_de_fonction
			| RETURN | RETURN operande_entier
			| EXIT | EXIT operande_entier
			;
else_part     :		ELIF test_bloc THEN liste_instructions else_part
			|ELSE liste_instructions
			|
			;
liste_cas      :	liste_cas filtre ')' liste_instructions double_virgule
			| filtre ')' liste_instructions double_virgule
			;

filtre          :	id |chaine  // mot -> id
			| filtre '|' id // mot -> id
			| filtre '|'  chaine
			|'*'
			;
liste_operandes   :	liste_operandes operande
			| operande
			| '$' '{' id '[' '*' ']' '}'
			;

concatenation     :     concatenation operande
					{
						if($1.result.U.name==NULL && $1.result.U.name==NULL)
						{
							char t1[20];
							sprintf(t1, "%d", $1.result.U.cst);
							char t2[20];
							sprintf(t2, "%d", $2.result.U.cst); 

							$$.result.U.name= strcat(t1,t2); 
						}
						

						else if($1.result.U.name==NULL && $1.result.U.name!=NULL)
						{
							char t1[20];
							sprintf(t1, "%d", $1.result.U.cst);
						 
							$$.result.U.name= strcat(t1,$1.result.U.name); 
						}


						else if($1.result.U.name!=NULL && $1.result.U.name==NULL)
						{
							char t2[20];
							sprintf(t2, "%d", $2.result.U.cst);
						 
							$$.result.U.name= strcat($2.result.U.name,t2); 
						}


						else if($1.result.U.name!=NULL && $1.result.U.name!=NULL)
						{
							$$.result.U.name= strcat($1.result.U.name,$2.result.U.name); 
						}
						
						else
						{
							printf("erreur concatenation impossible");
						}
					}
			|operande {$$.result=$1.result;}

			;
test_bloc         :   TEST test_expr 
				{
					$$.truelist=$2.truelist;
					$$.falselist=$2.falselist;
				};

test_expr         :     test_expr  tiret_o M test_expr2
			{
				complete($1.truelist,$3);
				$$.truelist=$4.truelist;
				$$.falselist=concat($1.falselist,$4.falselist);
			}
			|test_expr2
			{
				$$.truelist=$1.truelist;
				$$.falselist=$1.falselist;
			}
			;
		M : {$$=nextquad;};

test_expr2       : test_expr2 tiret_a M test_expr3
				{
					complete($1.truelist,$3);
					$$.truelist=$4.truelist;
					$$.falselist=concat($1.falselist,$4.falselist);
				}
			| test_expr3
			{
				$$.truelist=$1.truelist;
				$$.falselist=$1.falselist;
			}
			;
test_expr3      : 	'(' test_expr ')'
				{
					$$.truelist=$2.truelist;
					$$.falselist=$2.falselist;	
					}
			| '!' '(' test_expr ')'
			{
				$$.truelist=$3.falselist;
				$$.falselist=$3.truelist;
			}
			| test_instruction
			{
				$$.truelist=$1.truelist;
				$$.falselist=$1.falselist;
			}
			| '!' test_instruction
			{
				$$.truelist=$2.falselist;
				$$.falselist=$2.truelist;
			}
			;
test_instruction   : 	concatenation '=' concatenation
			|concatenation diff concatenation
			| operateur1 concatenation
			| operande eq operande {
				
				$$.truelist=crelist(nextquad);
				struct quadop q5;
				struct quad q=quad_make(IFEQ,$1.result,$3.result,q5);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,q5,q5,q5);
				gencode(q1);
			}
			| operande ne operande
			{
				struct quadop q5;
				$$.truelist=crelist(nextquad);
				struct quad q=quad_make(IFNE,$1.result,$3.result,q5);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,q5,q5,q5);
				gencode(q1);
			}
			| operande gt operande
			{
				struct quadop q5;
				$$.truelist=crelist(nextquad);
				struct quad q=quad_make(IFGT,$1.result,$3.result,q5);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,q5,q5,q5);
				gencode(q1);
			}
			| operande ge operande
			{
				struct quadop q5;
				$$.truelist=crelist(nextquad);
				struct quad q=quad_make(IFGE,$1.result,$3.result,q5);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,q5,q5,q5);
				gencode(q1);
			}
			| operande lt operande
			{
				struct quadop q5;
				$$.truelist=crelist(nextquad);
				struct quad q=quad_make(IFLT,$1.result,$3.result,q5);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,q5,q5,q5);
				gencode(q1);
			}
			| operande le  operande{
				struct quadop q5;
				$$.truelist=crelist(nextquad);
				struct quad q=quad_make(IFLE,$1.result,$3.result,q5);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,q5,q5,q5);
				gencode(q1);
			}
			;
operande           :    '$' '{' id '}' {$$.result=quadop_name($3);} | '$' '{' id '[' operande_entier ']' '}'
			|id {$$.result=quadop_name($1);}|entier {$$.result=quadop_cst($1);} | '$' entier | '$' '*' | '$' '?' // mot -> entier
			|  chaine
			| '$' '('  expr somme_entiere ')'
			| '$' '(' appel_de_fonction  ')'
			;
operateur1         :  tiret_n| tiret_z;
somme_entiere      :   somme_entiere '+' produit_entier
				{
					int t= $1.result.U.cst+$3.result.U.cst;
					struct quad q=quad_make(ADD,$1.result,$3.result,quadop_cst(t));
					gencode(q);
					$$.result.U.cst=t;
				}
			|  somme_entiere '-' produit_entier
				{
					int t= $1.result.U.cst-$3.result.U.cst;
					struct quad q=quad_make(MOINS,$1.result,$3.result,quadop_cst(t));
					gencode(q);
					$$.result.U.cst=t;
				}
			|produit_entier {$$.result.U.cst=$1.result.U.cst;}
			;
produit_entier : produit_entier '*' operande_entier
			{
				int t= $1.result.U.cst*$3.result.U.cst;
				struct quad q=quad_make(MULT,$1.result,$3.result,quadop_cst(t));
				gencode(q);
				$$.result.U.cst=t;
			}
			|produit_entier '/' operande_entier
			{
				int t= $1.result.U.cst / $3.result.U.cst;
				struct quad q=quad_make(DIV,$1.result,$3.result,quadop_cst(t));
				gencode(q);
				$$.result.U.cst=t;
			}
			|produit_entier '%' operande_entier
			{
				int t= $1.result.U.cst+$3.result.U.cst;
				struct quad q=quad_make(MOD,$1.result,$3.result,quadop_cst(t));
				gencode(q);
				$$.result.U.cst=t;
			}
			|operande_entier{$$.result.U.cst=$1.result.U.cst;}
			;

operande_entier     :	'$' '{' id '}' | '$' '{' id '[' operande_entier ']' '}' | '$' entier
			|'+' '$' '{' id '}' 
			|'-' '$' '{' id '}'
			|'+' '$' '{' id '[' operande_entier ']' '}'
			|'-' '$' '{' id '[' operande_entier ']' '}'
			|'-' '$' entier
			|'+' '$' entier
			| entier {$$.result=quadop_cst($1);} 
			|'-' entier
			|'+' entier
			|  '(' somme_entiere ')' {$$.result.U.cst=$2.result.U.cst;}
			;

declaration_de_fonction:  id  '(' ')' '{' decl_loc liste_instructions '}' ;

decl_loc            :   decl_loc LOCAL id '=' concatenation ';'
			|
			;
appel_de_fonction	: id liste_operandes
			| id
			;

%%
void yyerror (const char * msg)
{
    fprintf (stderr, "%s\n", msg);
}