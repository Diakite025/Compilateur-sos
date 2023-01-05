%{
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "quadop.h"
#include "context.h"
extern int yylex ();
extern void yyerror (const char * msg);

struct quad * globalcode=NULL;
size_t nextquad=0;
int nextemp=0;
pile * p=NULL;


char* newtemp()
{
     char* t=malloc(sizeof(char)*16);
     sprintf(t, "t%d", nextemp);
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
	
	struct 
	{
		struct quadop * result;
		char* type;
	}exprval;
	struct {
		struct addrcell * truelist;
	   	struct addrcell * falselist;
		char* type;
	   }tf;

	struct {
    struct addrcell*  next;
	char* type;
	} statementval;

	
};

%type <exprval> somme_entiere produit_entier operande_entier liste_operandes operande concatenation 
%type <tf> test_instruction  test_bloc test_expr test_expr2 test_expr3
%type <addr> M 
%type<statementval> decl_loc instruction programme liste_instructions else_part declaration_de_fonction appel_de_fonction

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

%left tiret_o
%left tiret_a
%right '!'
%nonassoc ne gt le ge lt eq
%left '+' '-'
%left '*' '/' '%'



%start programme

%%

programme: 		liste_instructions
				{
					$$.next=$1.next;
				};


liste_instructions :	liste_instructions ';' M instruction{ 
	         complete($1.next, $3) ;
             $$.next = $4.next; 
			 }
			| instruction{
				$$.next=$1.next;
			} ;
instruction : 		id '=' concatenation 
			{
				pile* ident=lookup($1,p);
				if(ident!=NULL)
				{
					struct quad q=quad_make(IFAFEC,quadop_name($1),$3.result,NULL);
					gencode(q);

				}
				else
					printf("variable non declarée");
	
			}
			| id '[' operande_entier ']' '='  concatenation
			| DECLARE id '[' entier ']'
			{
				pile* ident=lookup($2,p);
				if(ident==NULL)
				{
					
					p=pushctx(p);
					p=add_id(p,$2,1,"tableau",$4);
					
				}
				else
					printf("tableau existe déjà");

			}
			| IF test_bloc THEN M liste_instructions M else_part FI
			{
				if(strcmp($2.type,"Bool")==0)
				{
					complete($2.truelist,$4);
					complete($2.falselist,$6);
					$$.next=concat($5.next,$7.next);
				}
				
				else
					printf("erreur pas de bon type");
			}
			| FOR id DO liste_instructions DONE
			{
				$$.next=$4.next;
			}
			| FOR id in liste_operandes DO liste_instructions DONE
			{
               p=pushctx(p);
			   p=add_id(p,$2,1,$4.type,0);



			}
			| WHILE M test_bloc DO M liste_instructions DONE
			{
				if(strcmp($3.type,"Bool")==0)
                 {
					complete($3.truelist, $5) ;
					struct quad q=quad_make(GOTO,NULL,NULL,quadop_addr($2));
					gencode(q);
					complete($6.next, $2) ;
					$$.next = $3.falselist ;
				 }

				else
					printf("erreur pas de bon type");
			}
			| UNTIL M test_bloc DO M liste_instructions DONE
			{
				if(strcmp($3.type,"Bool")==0)
				{
					complete($3.falselist, $5) ;
					struct quad q=quad_make(GOTO,NULL,NULL,quadop_addr($2));
					gencode(q);
					complete($6.next, $2) ;
					$$.next = $3.truelist ;
				}
				else
					printf("erreur pas de bon type");
			}
			| CASE operande in liste_cas ESAC
			{

			}
			| Echo liste_operandes
			| READ   id 
			{
				pile* ident=lookup($2,p);
				if(ident==NULL)
				{
					p=pushctx(p);
					p=add_id(p,$2,1,"char",0);
				}
				else
					printf("la variable existe déjà");



				
			}
			| READ id '[' operande_entier ']'
			| declaration_de_fonction {
				//$$.next=crelist(0);
			}
			| appel_de_fonction {
				$$.next=crelist(0);
			}
			| RETURN {$$.next=crelist(0);}
			| RETURN operande_entier 
			{

			}
			| EXIT {$$.next=crelist(0);}
			| EXIT operande_entier
			;


else_part     :		ELIF  test_bloc THEN  M liste_instructions M else_part{
	       
		   if(strcmp($2.type,"Bool")==0)
		   {

		   complete($2.truelist,$4);
		   complete($2.falselist,$6);
		   $$.next=concat($5.next,$7.next);
		   struct quadop  * label;
		   struct quad q=quad_make(GOTO,NULL,NULL,label);
		   gencode(q);
		   }
		   else
				printf("erreur pas de bon type");

}
			|ELSE  liste_instructions{
				$$.next = $2.next ;
				struct quadop * label;
				struct quad q=quad_make(GOTO,NULL,NULL,label);
				gencode(q);
                   
			}
			|  {
				$$.next=crelist(nextquad);
				struct quadop * label;
				struct quad q=quad_make(GOTO,NULL,NULL,label);
				gencode(q);
			}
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
			{
				
			}
			| operande
			{
				$$.result=$1.result;
				$$.type=$1.type;

			}
			| '$' '{' id '[' '*' ']' '}'
			;

concatenation     :     concatenation operande
					{
						
					}
			|operande {$$.result=$1.result;}

			;
test_bloc         :   TEST test_expr 
				{
					if(strcmp($2.type,"Bool")==0)
					{
						$$.truelist=$2.truelist;
						$$.falselist=$2.falselist;
						strcpy($$.type,"Bool");
					}

					else
						printf("le type de l'expression est different de Bool"); 

				};

test_expr         :     test_expr  tiret_o M test_expr2
			{
				if(strcmp($1.type,$4.type)==0)
				{
					complete($1.falselist,$3);
					$$.falselist=$4.falselist;
					$$.truelist=concat($1.truelist,$4.truelist);
					strcpy($$.type,"Bool");
				}
				else
					printf("expression 1 et expression 2 sont de type different\n");
				
			}
			|test_expr2
			{
				$$.truelist=$1.truelist;
				$$.falselist=$1.falselist;
				strcpy($$.type,"Bool");
			}
			;
		M : {$$=nextquad;};

test_expr2       : test_expr2 tiret_a M test_expr3
				{
					if(strcmp($1.type,$4.type)==0)
					{
						complete($1.truelist,$3);
						$$.truelist=$4.truelist;
						$$.falselist=concat($1.falselist,$4.falselist);
						strcpy($$.type,"Bool");
					}
					else
						printf("expression 1 et expression 2 sont de type different\n");
				}
			| test_expr3
			{
				$$.truelist=$1.truelist;
				$$.falselist=$1.falselist;
				strcpy($$.type,"Bool");
			}
			;
test_expr3      : 	'(' test_expr ')'
				{
					$$.truelist=$2.truelist;
					$$.falselist=$2.falselist;	
					strcpy($$.type,"Bool");
				}
			| '!' '(' test_expr ')'
			{
				$$.truelist=$3.falselist;
				$$.falselist=$3.truelist;
				strcpy($$.type,"Bool");
			}
			| test_instruction
			{
				$$.truelist=$1.truelist;
				$$.falselist=$1.falselist;
				strcpy($$.type,"Bool");
			}
			| '!' test_instruction
			{
				$$.truelist=$2.falselist;
				$$.falselist=$2.truelist;
				strcpy($$.type,"Bool");

			}
			;
test_instruction   : 	concatenation '=' concatenation{
				if(strcmp($1.type,$3.type)==0)
				{
					struct quadop * label;
					$$.truelist=crelist(nextquad);
					struct quad q=quad_make(IFAFEC,$1.result, $3.result,label);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,label);
					gencode(q1);
					strcpy($$.type,"Bool");
				}

				else
					printf("operande 1 et operande 2 sont de type different\n");
}
			|concatenation diff concatenation{

				if(strcmp($1.type,$3.type)==0)
				{
					struct quadop*  label;
					$$.truelist=crelist(nextquad);
					struct quad q=quad_make(IFDIFF,$1.result, $3.result,label);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,label);
					gencode(q1);
					strcpy($$.type,"Bool");
				}

				else
					printf("operande 1 et operande 2 sont de type different\n");
			}
			| tiret_n concatenation{

				
				struct quadop * label;
				$$.truelist=crelist(nextquad);
				struct quad q=quad_make(TN,$2.result, NULL,label);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,NULL,NULL,label);
				gencode(q1);
				strcpy($$.type,"Bool");
			}
			| tiret_z concatenation{
				
				struct quadop * label;
				$$.truelist=crelist(nextquad);
				struct quad q=quad_make(TZ,$2.result, NULL,label);
				gencode(q);
				$$.falselist=crelist(nextquad);
				struct quad q1=quad_make(GOTO,NULL,NULL,label);
				gencode(q1);
				strcpy($$.type,"Bool");

			}
			| operande eq operande {
				
				if(strcmp($1.type,$3.type)==0)
				{
				
					$$.truelist=crelist(nextquad);
					struct quadop * q5;
					struct quad q=quad_make(IFEQ,$1.result,$3.result,q5);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,q5);
					gencode(q1);
					strcpy($$.type,"Bool");
				}

				else
					printf("operande 1 et operande 2 sont de type different\n");
			}
			| operande ne operande
			{
				if(strcmp($1.type,$3.type)==0)
				{
					struct quadop * q5;
					$$.truelist=crelist(nextquad);
					struct quad q=quad_make(IFNE,$1.result,$3.result,q5);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,q5);
					gencode(q1);
					strcpy($$.type,"Bool");
				}

				else
					printf("operande 1 et operande 2 sont de type different\n");
			}
			| operande gt operande
			{
				if(strcmp($1.type,$3.type)==0)
				{
					struct quadop * q5;
					$$.truelist=crelist(nextquad);
					struct quad q=quad_make(IFGT,$1.result,$3.result,q5);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,q5);
					gencode(q1);

					strcpy($$.type,"Bool");
				}

				else
					printf("operande 1 et operande 2 sont de type different\n");

			}
			| operande ge operande
			{
				if(strcmp($1.type,$3.type)==0)
				{
					struct quadop * q5;
					$$.truelist=crelist(nextquad);
					struct quad q=quad_make(IFGE,$1.result,$3.result,q5);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,q5);
					gencode(q1);
					strcpy($$.type,"Bool");
				}
				else
					printf("operande 1 et operande 2 sont de type different\n");
			}
			| operande lt operande
			{
				if(strcmp($1.type,$3.type)==0)
				{
					struct quadop * q5;
					$$.truelist=crelist(nextquad);
					struct quad q=quad_make(IFLT,$1.result,$3.result,q5);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,q5);
					gencode(q1);
					strcpy($$.type,"Bool");
				}
				else
					printf("operande 1 et operande 2 sont de type different\n");
			}
			| operande le  operande{

				if(strcmp($1.type,$3.type)==0)
				{
					struct quadop * q5;
					$$.truelist=crelist(nextquad);
					struct quad q=quad_make(IFLE,$1.result,$3.result,q5);
					gencode(q);
					$$.falselist=crelist(nextquad);
					struct quad q1=quad_make(GOTO,NULL,NULL,q5);
					gencode(q1);
					strcpy($$.type,"Bool");
				}

				else
					printf("operande 1 et operande 2 sont de type different\n");
			}
			;
operande    :    '$' '{' id '}' 
			{

				pile* ident=lookup($3,p);
				if(ident!=NULL)
					$$.result=quadop_name($3);
				else
					printf("identificateur %s introuvable\n",$3);
	         
			} 
		    | '$' '{' id '[' operande_entier ']' '}'
			{
				pile* ident=lookup($3,p);
				if(ident==NULL)
					printf("identificateur %s introuvable\n",$3);
			}
			|id {

				pile* ident=lookup($1,p);
				if(ident!=NULL)
				{
					$$.result=quadop_name($1);
					strcpy($$.type,"char");
				}
				else
					printf("identificateur %s introuvable\n",$1);
			}
			|entier {
				printf("///////");
				$$.result=quadop_cst($1);
				printf("##### %d",$1);
				strcpy($$.type,"int");
			} 
			| '$' entier 
			{
				$$.result=quadop_cst($2);

			} 
            | '$' '*' 
			| '$' '?' // mot -> entier
			|  chaine
			| '$' '('  expr somme_entiere ')' {
				$$.result=$4.result;
			}
			| '$' '(' appel_de_fonction  ')'
			;
somme_entiere      :   somme_entiere '+' produit_entier
				{
					p=pushctx(p);
				    char * t=newtemp(); 
					p=add_id(p,t,1,"int",0);
					struct quadop * T=quadop_name(t);
					if(strcmp($1.type,$3.type)!=0)
					{
						printf("addition de types différents\n");
					}
					else{
                    struct quad q=quad_make(ADD,$1.result,$3.result,T);
					gencode(q);
					$$.result=T;
					strcpy($$.type,$1.type);
					}
					
					
				}
			|  somme_entiere '-' produit_entier
				{
					p=pushctx(p);
				    char * t=newtemp(); 
					p=add_id(p,t,1,"int",0);
					struct quadop * T=quadop_name(t);
					if(strcmp($1.type,$3.type)!=0)
					{
						printf("soustraction de types différents\n");
					}
					else{
					struct quad q=quad_make(MOINS,$1.result,$3.result,T);
					gencode(q);
					$$.result=T;
					strcpy($$.type,$1.type);
					}
					
				}
			|produit_entier {
				$$.result=$1.result;
				strcpy($$.type,$1.type);
				}
			;
produit_entier : produit_entier '*' operande_entier
			{
				p=pushctx(p);
				char * t=newtemp(); 
				p=add_id(p,t,1,"int",0);
				struct quadop * T=quadop_name(t);
				if(strcmp($1.type,$3.type)!=0){
						printf("multiplication de types différents\n");
				}
				else{
					struct quad q=quad_make(MULT,$1.result,$3.result,T);
					gencode(q);
					$$.result=T;
					strcpy($$.type,$1.type);
				}
				
			}
			|produit_entier '/' operande_entier
			{
				p=pushctx(p);
				char * t=newtemp(); 
				p=add_id(p,t,1,"int",0);
				struct quadop * T=quadop_name(t);
				if(strcmp($1.type,$3.type)!=0){
						printf("division de types différents\n");
				}
				else{
					struct quad q=quad_make(DIV,$1.result,$3.result,T);
					gencode(q);
					$$.result=T;
					strcpy($$.type,$1.type);
				}
				
			}
			|produit_entier '%' operande_entier
			{
				p=pushctx(p);
				char * t=newtemp(); 
				p=add_id(p,t,1,"int",0);
				struct quadop * T=quadop_name(t);
				if(strcmp($1.type,$3.type)!=0){
						printf("modulo de types différents\n");
					}
				else{
					struct quad q=quad_make(MOD,$1.result,$3.result,T);
					gencode(q);
					$$.result=T;
					strcpy($$.type,$1.type);
				}
				
			}
			|operande_entier{
				$$.result=$1.result;
				strcpy($$.type,$1.type);
				}
			;

operande_entier     :	'$' '{' id '}' 
			{
				if(lookup($3,p)!=NULL)
				{
					printf("la variable %s est introuvable \n",$3);
				}
			}
            | '$' '{' id '[' operande_entier ']' '}' 
			{
				if(lookup($3,p)!=NULL)
				{
					printf("le tableau %s est introuvable \n",$3);
				}
			}
            | '$' entier {
				$$.result=quadop_cst($2);
			}
			|'+' '$' '{' id '}' 
			{
				if(lookup($4,p)!=NULL)
				{
					printf("la variable %s est introuvable \n",$4);
				}
			}
			|'-' '$' '{' id '}'
			{
				if(lookup($4,p)!=NULL)
				{
					printf("la variable %s est introuvable \n",$4);
				}
			}
			|'+' '$' '{' id '[' operande_entier ']' '}'
			{
				if(lookup($4,p)!=NULL)
				{
					printf("le tableau %s est introuvable \n",$4);
				}
			}
			|'-' '$' '{' id '[' operande_entier ']' '}'
			{
				if(lookup($4,p)!=NULL)
				{
					printf("le tableau %s est introuvable \n",$4);
				}

			}
			|'-' '$' entier {
                $$.result=quadop_cst($3);
			}
			|'+' '$' entier
			{
                $$.result=quadop_cst($3);
				
			}
			| entier {
				$$.result=quadop_cst($1);
				printf("%d",$1);
				strcpy($$.type,"int");
				} 
			|'-' entier {
                $$.result=quadop_cst($2);
				strcpy($$.type,"int");
			}
			|'+' entier{
				$$.result=quadop_cst($2);
				strcpy($$.type,"int");
			}
			|  '(' somme_entiere ')'
			{
				$$.result=$2.result;
				strcpy($$.type,"int");
			}
			;

declaration_de_fonction:  id  '(' ')' '{' decl_loc liste_instructions '}' 
			{
				p=pushctx(p);
				if(lookup($1,p)==NULL)
				{
					p=add_id(p,$1,1,"FUN",0);
					strcpy($$.type,p->contex->type_id);
				}
				else
					printf("la fonction existe déjà\n");
			
			};


decl_loc            :   decl_loc LOCAL id '=' concatenation ';'
			{
				
				
				p=pushctx(p);
				if(lookup($3,p)==NULL)
				{
					p=add_id(p,$3,1,$5.type,0);
					strcpy($$.type,$5.type);
					struct quad q=quad_make(IFAFEC,$5.result,NULL,quadop_name($3));
					gencode(q);
				}
				else
					printf("l'identificateur existe déjà\n");
			}
			|
			;
appel_de_fonction	: id liste_operandes
		{
			p=pushctx(p);
			struct pile* ident= lookup($1,p);
			if(ident!=NULL)
			{
				if(strcmp(ident->contex->type_id,"FUN")!=0)
				{
					printf("appel incorrect\n");
				}
			
			}
			else
				printf("la fonction n'existe pas\n");
		}
			| id
			{
				{
			p=pushctx(p);
			struct pile* ident= lookup($1,p);
			if(ident!=NULL)
			{
				if(strcmp(ident->contex->type_id,"FUN")!=0)
				{
					printf("appel incorrect\n");
				}
			
			}
			else
				printf("la fonction n'existe pas\n");
		}
			}
			;

%%
void yyerror (const char * msg)
{
    fprintf (stderr, "%s\n", msg);
}
