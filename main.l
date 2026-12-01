%option noyywrap
%{
    #define YYSTYPE double
    #include<stdio.h>
    #include<stdlib.h>
    #include<string.h>
    #include "main.tab.h"
    void yyerror(char *);
    extern char strbuf[];
%}
%%
"var"   {return VAR;}
"int"   {return INT;}
"float" {return FLOAT;}
"char"  {return CHAR;}
"bool"  {return BOOL;}
"True"  {return TRUE;}
"False" {return FALSE;}
"if"    {return IF;}
"elif"  {return ELIF;}
"else"  {return ELSE;}
"while" {return WHILE;}
"for"   {return FOR;}
"in"    {return IN;}
"range" {return RANGE;}
"func"  {return FUNC;}
"return"    {return RETURN;}
"print" {return PRINT;}
"add"   {return ADD;}
"sub"   {return SUB;}
"mul"   {return MUL;}
"div"   {return DIV;}
"mod"   {return MOD;}
"equal" {return EQUAL;}
"not_equal"  {return NOT_EQUAL;}
"greater_than"  {return GREATER_THAN;}
"less_than" {return LESS_THAN;}
"greater_equal"  {return GREATER_EQUAL;}
"less_equal"    {return LESS_EQUAL;}

[a-z]   {
            yylval=*yytext-'a';
            return VARIABLE;
        }

[0-9]+(\.[0-9]+)?   {
    yylval=atof(yytext);
    return NUMBER;
}

\"[^\"\n]*\" {
    memcpy(strbuf, yytext+1, yyleng-2);
    strbuf[yyleng-2]='\0';
    return STRING;
}

'[^'\n]'    {yylval=yytext[1];return CHARLIT;}

[():,=] {return *yytext;}

\n  {return SEMICOLON;}

[ \t\r] ;

.   {yyerror("Unknown character");
exit(1);
}

%%
