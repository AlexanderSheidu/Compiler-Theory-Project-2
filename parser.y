/* CMSC 430 Compiler Theory and Design
   Project 4
   UMGC CITE
   Spring 2025
   2/25/2025
   Alexander Sheidu
   
   Project 4 Parser with semantic actions for static semantic errors */

%{
#include <string>
#include <vector>
#include <map>

using namespace std;

#include "types.h"
#include "listing.h"
#include "symbols.h"

int yylex();
Types find(Symbols<Types>& table, CharPtr identifier, string tableName);
void yyerror(const char* message);

Symbols<Types> scalars;
Symbols<Types> lists;

%}

%define parse.error verbose

%union {
	CharPtr iden;
	Types type;
}

%token <iden> IDENTIFIER

%token <type> INT_LITERAL CHAR_LITERAL REAL_LITERAL HEX_LITERAL

%token ADDOP MULOP RELOP ANDOP ARROW EXPOP NEGOP REMOP

%token BEGIN_ CASE CHARACTER ELSE END ENDSWITCH FUNCTION INTEGER IS LIST OF OTHERS
	RETURNS SWITCH WHEN REAL HEX IF THEN ELSIF ENDIF FOLD ENDFOLD RIGHT LEFT

%type <type> list expressions body type statement_ statement cases case expression
	term primary

%%

function:	
	function_header optional_variable body ;
	
		
function_header:	
	FUNCTION IDENTIFIER RETURNS type ';' ;

type:
	INTEGER {$$ = INT_TYPE;} |
	REAL {$$ = REAL_TYPE;} |
	CHARACTER {$$ = CHAR_TYPE; };
	
optional_variable:
	optional_variable variable |
	%empty ;

variable:	
	IDENTIFIER ':' type IS statement ';' { if (scalars.find($1, $3)) printf("\nSemantic Error, Duplicate Scalar scalar"); checkAssignment($3, $5, "Variable Initialization"); scalars.insert($1, $3); }  |
	IDENTIFIER ':' LIST OF type IS list ';' { if (lists.find($1, $7)) printf("\nSemantic Error, Duplicate List a_list"); checkListType($5, $7); lists.insert($1, $5);} ;

list:
	'(' expressions ')' {$$ = checkFold($2);} ;	

expressions:
	expressions ',' expression | 
	expression ;

body:
	BEGIN_ statement_ END ';' {$$ = $2;} ;
    
statement_:
	statement ';' |
	error ';' {$$ = MISMATCH;} ;
	
statement:
	expression |
	WHEN condition ',' expression ':' expression 
		{$$ = checkWhen($4, $6);} |
	IF condition THEN statement_ elsifs ELSE statement_ ENDIF {$$ = checkElse($7);} | 	
	SWITCH expression IS cases OTHERS ARROW statement ';' ENDSWITCH 
		{$$ = checkSwitch($2, $4, $7);} ; |
	FOLD direction ADDOP list ENDFOLD; |
	FOLD direction MULOP list ENDFOLD;
	
	
direction:
	LEFT | RIGHT;

cases:
	cases case {$$ = checkCases($1, $2);} |
	%empty {$$ = NONE;} ;
	
case:
	CASE INT_LITERAL ARROW statement ';' {$$ = $4;} |
	CASE REAL_LITERAL ARROW statement ';' {$$ = $4;} ;

elsifs:
	elsifs elsif |
	%empty;
	
elsif:
	ELSIF condition THEN INT_LITERAL  ';' ; |
	ELSIF condition THEN HEX_LITERAL  ';' ; |
	ELSIF condition THEN REAL_LITERAL ';' ; |
	ELSIF condition THEN statement_ ; 	

condition:
	condition ANDOP relation |
	relation ;

relation:
	'(' condition')' |
	expression RELOP expression {checkRelation($1, $3);} ;
	
expression:
	expression ADDOP term {$$ = checkArithmetic($1, $3);} |
	term ;
      
term:
	NEGOP primary {$$ = checkArithmetic($2, $2);} |
	term MULOP primary {$$ = checkArithmetic($1, $3);} |
	term EXPOP primary {$$ = checkArithmetic($1, $3);} |
	term REMOP primary {$$ = checkRemOp($1, $3);}  |	
	primary ;

primary:
	'(' expression ')' {$$ = $2;} |
	INT_LITERAL | 
	CHAR_LITERAL |
	REAL_LITERAL |
	HEX_LITERAL  |
	IDENTIFIER '(' expression ')' {$$ = find(lists, $1, "List"); checkSubscript($3); checkFold($3);} |
	IDENTIFIER  {$$ = find(scalars, $1, "Scalar");} ;

%%

Types find(Symbols<Types>& table, CharPtr identifier, string tableName) {
	Types type;
	if (!table.find(identifier, type)) {
		appendError(UNDECLARED, tableName + " " + identifier);
		return MISMATCH;
	}
	return type;
}

void yyerror(const char* message) {
	appendError(SYNTAX, message);
}

int main(int argc, char *argv[]) {
	firstLine();
	yyparse();
	lastLine();
	return 0;
} 
