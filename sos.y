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
     char* t=malloc(sizeof(char)*16);
     sprintf(t, "t%d", nextemp);
     nextemp++;
     return t;
}


int newtemp_int()
{
	int t=nextemp++;
	return t;
}

float newtemp_float()
{
	int t= 1.;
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
	    struct {
    struct addrcell*  next;} statementval;

	
};

%type <exprval> somme_entiere produit_entier operande_entier operande concatenation 
%type <tf> test_instruction  test_bloc test_expr test_expr2 test_expr3
%type <addr> M N M1
%type<statementval>  instruction liste_instructions else_part declaration_de_fonction appel_de_fonction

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

liste_instructions :	liste_instructions ';' M instruction{ 
	         complete($1.next, $3) ;
             $$.next = $4.next; }
			| instruction{
				$$.next=$1.next;
			} ;
instruction : 		id '=' concatenation
			| id '[' operande_entier ']' '='  concatenation
			| DECLARE id '[' entier ']'
			| IF test_bloc THEN M liste_instructions M1 else_part FI
			{
				
				
				complete($2.truelist,$4);
				complete($2.falselist,$6);
				$$.next=concat($5.next,$7.next);
				
				
			}
			| FOR id DO liste_instructions DONE
			{
				$$.next=$4.next;
			}
			| FOR id in liste_operandes DO liste_instructions DONE
			{
               
			}
			| WHILE M test_bloc DO N liste_instructions DONE
			{
                 complete($3.truelist, $5) ;
                 complete($6.next, $2) ;
                 $$.next = $3.falselist ;
			}
			| UNTIL M test_bloc DO N liste_instructions DONE
			{
                 complete($3.truelist, $5) ;
                 complete($6.next, $2) ;
                 $$.next = $3.falselist ;
			}
			| CASE operande in liste_cas ESAC
			{

			}
			| Echo liste_operandes
			| READ   id | READ id '[' operande_entier ']'
			| declaration_de_fonction {
				$$.next=$1.next;
			}
			| appel_de_fonction {
				$$.next=$1.next;
			}
			| RETURN | RETURN operande_entier
			| EXIT | EXIT operande_entier
			;
N: {
	$$=nextquad;
}
M1: {
	$$=nextquad;
}

else_part     :		ELIF  test_bloc THEN  M liste_instructions N else_part{
	       complete($2.truelist,$4);
		   complete($2.falselist,$6);
		   $$.next=concat($5.next,$7.next);

}
			|ELSE  liste_instructions{
				$$.next = $2.next ;
                   
			}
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
			| tiret_n concatenation
			| tiret_z concatenation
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
somme_entiere      :   somme_entiere '+' produit_entier
				{
				    t=newtemp(); 
					struct quad q=quad_make(ADD,$1.result,$3.result,t);
					gencode(q);
					$$.result=t;
					
				}
			|  somme_entiere '-' produit_entier
				{
					t=newtemp();
					struct quad q=quad_make(MOINS,$1.result,$3.result,t);
					gencode(q);
					$$.result=t;
					
				}
			|produit_entier {$$.result=$1.result;}
			;
produit_entier : produit_entier '*' operande_entier
			{
				t=newtemp(); 
				struct quad q=quad_make(MULT,$1.result,$3.result,t);
				gencode(q);
				$$.result=t;
				
			}
			|produit_entier '/' operande_entier
			{
				t=newtemp(); 
				struct quad q=quad_make(DIV,$1.result,$3.result,t);
				gencode(q);
				$$.result=t;
				
			}
			|produit_entier '%' operande_entier
			{
				t=newtemp(); 
				struct quad q=quad_make(MOD,$1.result,$3.result,t);
				gencode(q);
				$$.result=t;
				
			}
			|operande_entier{$$.result=$1.result;}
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
			|  '(' somme_entiere ')' {$$.result=$2.result;}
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