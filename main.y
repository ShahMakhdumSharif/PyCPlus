%{
    #define YYSTYPE double
    #include<stdio.h>
    void yyerror(char *);
    int yylex(void);
    extern FILE *yyin;

    double sym[26]; //variable storing
    int visited[26]; //variable declare hoile 1 hobe
    int vtype[26]; //var type(0 float, 1 int, 2 char, 3 bool)
    char strbuf[1000]; //last string seen by the scanner

    int run=1; //1=execute, 0=skip
    int taken=0; //1=a branch of current if/elif/else ran
    int pt=0; //type of the last expression used by print
    int cur_type=0; //type of current declaration lsit


    void print_string(void){
        printf("%s\n", strbuf);
    }

    void print_value(double v){
        if(pt==2)
            printf("%c\n", (int)v);
        else if(pt==3)
        {
            if(v!=0)    
                printf("True\n");
            else 
                printf("False\n");
        }
        else
            printf("%g\n", v);
    }

    double convert(double v, int t){
        if(t==1||t==2)
            return (int)v;
        if(t==3)
            return v!=0;
        return v;
    }
%}

%token NUMBER VARIABLE STRING CHARLIT TRUE FALSE SEMICOLON
%token VAR INT FLOAT CHAR BOOL
%token IF ELIF ELSE WHILE FOR IN RANGE FUNC RETURN PRINT
%token ADD SUB MUL DIV MOD
%token EQUAL NOT_EQUAL GREATER_THAN LESS_THAN GREATER_EQUAL LESS_EQUAL

%%
program:
        program line
        | 
        ;
line:
        statement SEMICOLON
        | cond_block
        |SEMICOLON
        ;
statement:
        decl_stmt
        |assign_stmt
        |print_stmt
        |while_stmt
        |for_stmt
        |func_def
        |call_stmt
        ;

decl_stmt:
        VAR ':' type {cur_type=(int)$3;} var_list
        ;

var_list:
        var_item
        | var_list ',' var_item
        ;

var_item:
        VARIABLE '=' expression
            {
                visited[(int)$1] = 1;
                vtype[(int)$1] = cur_type;
                sym[(int)$1] = convert($3, cur_type);
            }
        | VARIABLE
            {
                visited[(int)$1] = 1;
                vtype[(int)$1] = cur_type;
                sym[(int)$1] = 0;
            }
        ;

type:
        FLOAT   {$$=0;}
        |INT    {$$=1;}
        |CHAR   {$$=2;}
        |BOOL   {$$=3;}
        ;
assign_stmt:
        VARIABLE '=' expression
            {
                if(run){
                    if(!visited[(int)$1]){
                        printf("Error: variable %c is not declared\n", 'a'+(int)$1);
                        YYABORT;
                    }
                    else
                        sym[(int)$1]=convert($3, vtype[(int)$1]);
                }
            }
        ;
print_stmt:
        PRINT '(' expression ')'
            {
                if(run)
                    print_value($3);
            }
        |PRINT '(' STRING ')'
            {
                if(run)
                    print_string();
            }
        ;
body:
        print_stmt
        | assign_stmt
        ;
cond_block:
        if_part SEMICOLON
        | if_part SEMICOLON tail
        ;
tail:
        elif_part SEMICOLON
        |elif_part SEMICOLON tail
        | else_part SEMICOLON
        ;
if_part:
        IF expression ':'
            {
                run=($2!=0);
                taken=run;
            }
        body
            { run =1;}
        ;
elif_part:
        ELIF expression ':'
            {
                if(taken)
                    run=0;
                else
                {
                    run=($2!=0);
                    taken=run;
                }
            }
        body    
            {run=1;}
        ;
else_part:
        ELSE ':'
            {run =!taken;}
        body    
            {run=1;}
        ;
while_stmt:
        WHILE expression ':'
            {run=0;}
        body    
            {run=1;printf("While loop\n");}
        ;
for_stmt:
        FOR VARIABLE IN RANGE '(' expression ')' ':' PRINT '(' STRING ')'
            {
                int n;
                if(run){
                    for(n=0;n<(int)$6;n++)
                        print_string();
                }
            }
        | FOR VARIABLE IN RANGE '(' expression ')' ':' PRINT '(' expression ')'
            {
                int n;
                if(run){
                    for(n=0;n<(int)$6;n++)
                        print_value($11);
                }
            }
        ;
func_def:
        FUNC VARIABLE '(' param_list ')' ':'
            {run=0;}
        RETURN expression
            {run=1; printf("Function definition\n");}
        ;
param_list:
        
        | params
        ;
params:
        param
        |params ',' param
        ;
param:
        type VARIABLE
        ;
call_stmt:
        VARIABLE '('
            {run=0;}
        arg_list ')'
            {run=1;printf("Function call\n");}
        ;
arg_list:

        |args 
        ;
args:
        expression
        |args ',' expression
        ;
expression:
        NUMBER  {pt=0;}
        |CHARLIT    {pt=2;}
        |TRUE   {$$=1;pt=3;}
        |FALSE  {$$=0;pt=3;}
        |VARIABLE
            {
                if(run && !visited[(int)$1]){
                    printf("Error: variable %c is not declared\n", 'a'+(int)$1);
                    YYABORT;
                }
                $$=sym[(int)$1];
                pt=vtype[(int)$1];
            }
        |ADD '(' add_list ')'   {$$=$3;pt=0;}
        |SUB '(' sub_list ')'   {$$=$3;pt=0;}
        |MUL '(' mul_list ')'  {$$=$3;pt=0;}
        |DIV '(' expression ',' expression ')'
            {
                if($5==0)
                {
                    if(run){
                        printf("Runtime error: division by zero\n");
                        YYABORT;
                    }
                    $$=0;
                }
                else    
                    $$=$3/$5;
                pt=0;
            }
        |MOD '(' expression ',' expression ')'
            {
                if ((int)$5==0){
                    if(run){
                        printf("Runtime error: div by 0\n");
                        YYABORT;
                    }
                    $$=0;
                }
                else
                    $$=(int)$3%(int)$5;
                pt=0;
            }
        |EQUAL '(' expression ',' expression ')'    {$$=($3==$5);;pt=3;}
        |NOT_EQUAL '(' expression ',' expression ')'    {$$=($3!=$5);pt=3;}
        |GREATER_THAN '(' expression ',' expression ')'     {$$=($3>$5);pt=3;}
        |LESS_THAN '(' expression ',' expression ')'    {$$=($3<$5);pt=3;}
        |GREATER_EQUAL '(' expression ',' expression ')'    {$$=($3>=$5);pt=3;}
        |LESS_EQUAL '(' expression ',' expression ')'   {$$=($3<=$5);pt=3;}
        ;
add_list:
        expression ',' expression   {$$=$1+$3;}
        |add_list ',' expression    {$$=$1+$3;}
        ;
sub_list:
        expression ',' expression {$$=$1-$3;}
        |sub_list ',' expression {$$=$1-$3;}
        ;
mul_list:
        expression ',' expression {$$=$1*$3;}
        |mul_list ',' expression {$$=$1*$3;}
        ;
%%
void yyerror(char *s){
    printf("%s\n", s);
}

int main(void){
    yyin=fopen("datatypes.txt", "r");
    if(yyin==NULL){
        fprintf(stderr, "Can't open input.txt\n");
        return 1;
    }
    freopen("output.txt", "w", stdout);
    if(yyparse()!=0)
        return 1;
    return 0;
}