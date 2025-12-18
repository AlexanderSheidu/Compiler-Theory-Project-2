/* CMSC 430 Compiler Theory and Design
   Project 4
   UMGC CITE
   Spring 2025
   2/25/2025
   Alexander Sheidu */

/* This file contains flex input file */

%{
#include <cstdio>
#include <string>
#include <vector>

using namespace std;

#include "types.h"
#include "listing.h"
#include "tokens.h"

%}

%option noyywrap

ws		[ \t\r]+
comment		"//".*\n
line		[\n]
id		[A-Za-z]([A-Za-z0-9_])*
digit		[0-9]
dec		{digit}+
real  {dec}?"."{dec}([Ee][+-]?{dec})?
hex		"#"[A-Fa-f0-9]*
char		'.'
punc		[\(\),:;]
%%

{ws}		{ ECHO; }
{comment}	{ ECHO; nextLine(); }
{line}		{ ECHO; nextLine(); }
"+"		{ ECHO; return(ADDOP); }
"*"		{ ECHO; return(MULOP); }
"&"		{ ECHO; return(ANDOP); }
"="		{ ECHO; return(RELOP); }
"<"		{ ECHO; return(RELOP); }
"<="		{ ECHO; return(RELOP); }
">"		{ ECHO; return(RELOP); }
">="		{ ECHO; return(RELOP); }
"<>"		{ ECHO; return(RELOP); }
"=>"		{ ECHO; return(ARROW); }
"^"		{ ECHO; return(EXPOP); }
"~"		{ ECHO; return(NEGOP); }
"%"		{ ECHO; return(REMOP); }
begin		{ ECHO; return(BEGIN_); }
case		{ ECHO; return(CASE); }
character	{ ECHO; return(CHARACTER); }
end		{ ECHO; return(END); }
endswitch	{ ECHO; return(ENDSWITCH); }
function	{ ECHO; return(FUNCTION); }
integer		{ ECHO; return(INTEGER); }
real		{ ECHO; return(REAL); }
hex		{ ECHO; return(HEX); }
is		{ ECHO; return(IS); }
list		{ ECHO; return(LIST); }
of		{ ECHO; return(OF); }
others		{ ECHO; return(OTHERS); }
returns		{ ECHO; return(RETURNS); }
switch		{ ECHO; return(SWITCH); }
when		{ ECHO; return(WHEN); }
if	{ ECHO; return(IF);}
else	{ ECHO; return(ELSE);}
then	{ ECHO; return(THEN);}
elsif	{ ECHO; return(ELSIF);}
endif	{ ECHO; return(ENDIF);}
fold	{ ECHO; return(FOLD);}
endfold	{ ECHO; return(ENDFOLD);}
left   { ECHO; return(LEFT); }
right  { ECHO; return(RIGHT); } 

{id}		{ ECHO; yylval.iden = (CharPtr)malloc(yyleng + 1); 
			strcpy(yylval.iden, yytext); return(IDENTIFIER);}
{dec}		{ ECHO; yylval.type = INT_TYPE; return(INT_LITERAL); }
{char}		{ ECHO; yylval.type = CHAR_TYPE; return(CHAR_LITERAL); }
{real}		{ ECHO; yylval.type = REAL_TYPE; return(REAL_LITERAL); }
{hex}		{ ECHO; yylval.type = INT_TYPE; return(HEX_LITERAL); }
{punc}		{ ECHO; return(yytext[0]); }
.		{ ECHO; appendError(LEXICAL, yytext); }
%%
