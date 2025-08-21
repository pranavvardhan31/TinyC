%{

	#include "TinyC3_22CS10050_22CS10019_translator.h"	
	#include "y.tab.h" 		
	#include <math.h>
	#include <string.h>
%}


/* KEYWORD */
KEYWORD 					"auto"|"break"|"case"|"char"|"const"|"continue"|"default"|"do"|"double"|"else"|"enum"|"extern"|"float"|"for"|"goto"|"if"|"inline"|"int"|"long"|"register"|"restrict"|"return"|"short"|"signed"|"sizeof"|"static"|"struct"|"switch"|"typedef"|"union"|"unsigned"|"void"|"volatile"|"while"|"_Bool"|"_Complex"|"_Imaginary"

/* IDENTIFIER */
DIGIT						[0-9]
IDENTIFIER_NONDIGIT 		[a-zA-Z]|"_"
IDENTIFIER 					{IDENTIFIER_NONDIGIT}({IDENTIFIER_NONDIGIT}|{DIGIT})*

%x multi_line_comment
%x single_line_comment


/* CONSTANT */
INTEGER_CONSTANT            [0-9]+

FLOATING_CONSTANT			({FRACTIONAL_CONSTANT}{EXPONENT_PART}?)|({DIGIT_SEQUENCE}{EXPONENT_PART})
FRACTIONAL_CONSTANT			({DIGIT_SEQUENCE}?"."{DIGIT_SEQUENCE})|({DIGIT_SEQUENCE}".")
EXPONENT_PART				("e"{SIGN}?{DIGIT_SEQUENCE})|("E"{SIGN}?{DIGIT_SEQUENCE})
SIGN 						"+"|"-"
DIGIT_SEQUENCE				[0-9]+


ESCAPE_SEQUENCE				"\'"|"\""|"\?"|"\\"|"\a"|"\b"|"\f"|"\n"|"\r"|"\t"|"\v"
C_CHAR 						[^'\\\n]|{ESCAPE_SEQUENCE}
C_CHAR_SEQUENCE				{C_CHAR}+
CHARACTER_CONSTANT          \'{C_CHAR}\'

CONSTANT                    {INTEGER_CONSTANT}|{FLOATING_CONSTANT}|{CHARACTER_CONSTANT}

/* STRING-LITERALS */
S_CHAR  					{ESCAPE_SEQUENCE}|[^("\""|"\\"|"\n")]
S_CHAR_SEQUENCE				{S_CHAR}+
STRING_LITERAL 				"\""{S_CHAR_SEQUENCE}?"\""

/* PUNCTUATOR */
PUNCTUATOR 					"["|"]"|"("|")"|"{"|"}"|"."|"->"|"++"|"--"|"&"|"*"|"+"|"-"|"~"|"!"|"/"|"%"|"<<"|">>"|"<"|">"|"<="|">="|"=="|"!="|"^"|"|"|"&&"|"||"|"?"|":"|";"|"..."|"="|"*="|"/="|"%="|"+="|"-="|"<<="|">>="|"&="|"^="|"|="|","|"#"

/* COMMENTS */
MULTI_LINE_COMMENT          "/\\*([^*]|\\*+[^*/])*\\*+/"
SINGLE_LINE_COMMENT         "//[^\n]*"
COMMENT 					{SINGLE_LINE_COMMENT}|{MULTI_LINE_COMMENT} 




%%
{KEYWORD}		{
    if(strcmp(yytext,"auto")==0)			 return AUTO; 
    if(strcmp(yytext,"break")==0)			 return BREAK; 
    if(strcmp(yytext,"case")==0)			 return CASE; 
    if(strcmp(yytext,"char")==0)		  	 return CHAR_TYPE; 
    if(strcmp(yytext,"const")==0)			 return CONST; 
    if(strcmp(yytext,"continue")==0)		 return CONTINUE; 
    if(strcmp(yytext,"default")==0)			 return DEFAULT; 
    if(strcmp(yytext,"do")==0)				 return DO; 
    if(strcmp(yytext,"double")==0)			 return DOUBLE; 
    if(strcmp(yytext,"else")==0)			 return ELSE; 
    if(strcmp(yytext,"enum")==0)			 return ENUM; 
    if(strcmp(yytext,"extern")==0)			 return EXTERN; 
    if(strcmp(yytext,"float")==0)			 return FLOAT_TYPE; 
    if(strcmp(yytext,"for")==0)				 return FOR; 
    if(strcmp(yytext,"goto")==0)			 return GOTO; 
    if(strcmp(yytext,"signed")==0)		  	 return SIGNED; 
    if(strcmp(yytext,"struct")==0)			 return STRUCT; 
    if(strcmp(yytext,"_Imaginary")==0)		 return _IMAGINARY; 
    if(strcmp(yytext,"short")==0)			 return SHORT; 
    if(strcmp(yytext,"_Complex")==0)		 return _COMPLEX; 
    if(strcmp(yytext,"register")==0)		 return REGISTER; 
    if(strcmp(yytext,"void")==0)			 return VOID_TYPE; 
    if(strcmp(yytext,"restrict")==0)		 return RESTRICT;  
    if(strcmp(yytext,"unsigned")==0)		 return UNSIGNED; 
    if(strcmp(yytext,"return")==0)			 return RETURN; 
    if(strcmp(yytext,"volatile")==0)		 return VOLATILE; 
    if(strcmp(yytext,"while")==0)			 return WHILE; 
    if(strcmp(yytext,"sizeof")==0)			 return SIZEOF; 
    if(strcmp(yytext,"_Bool")==0)			 return _BOOL; 
    if(strcmp(yytext,"if")==0)				 return IF; 
    if(strcmp(yytext,"static")==0)			 return STATIC; 
    if(strcmp(yytext,"inline")==0)			 return INLINE; 
    if(strcmp(yytext,"int")==0)				 return INT_TYPE; 
    if(strcmp(yytext,"switch")==0)			 return SWITCH; 
    if(strcmp(yytext,"long")==0)			 return LONG; 
    if(strcmp(yytext,"typedef")==0)			 return TYPEDEF; 
    if(strcmp(yytext,"union")==0)			 return UNION; 
}
{IDENTIFIER}        {yylval.symbol = currentST->lookup(yytext); return IDENTIFIER;}
{INTEGER_CONSTANT}          {yylval.int_value = atoi(yytext); return INTEGER_CONSTANT;}
{FLOATING_CONSTANT}			{yylval.float_value = strdup(yytext); return FLOAT_CONSTANT;}
{CHARACTER_CONSTANT}		{yylval.char_value = strdup(yytext); return CHARACTER_CONSTANT;}
{STRING_LITERAL}    {yylval.sval = strdup(yytext); return STRING_LITERAL;}
{PUNCTUATOR}    {
    if(strcmp(yytext,"[") == 0)     return SQUARE_OPEN_BRACKET;
	if(strcmp(yytext,"]") == 0)     return SQUARE_CLOSE_BRACKET;
	if(strcmp(yytext,"(") == 0)     return ROUND_OPEN_BRACKET;
	if(strcmp(yytext,")") == 0)     return ROUND_CLOSE_BRACKET;
	if(strcmp(yytext,"{") == 0)     return CURLY_OPEN_BRACKET;
	if(strcmp(yytext,"}") == 0)     return CURLY_CLOSE_BRACKET;
	if(strcmp(yytext,".") == 0)     return DOT;
	if(strcmp(yytext,"->") == 0)    return IMPLIES;
	if(strcmp(yytext,"++") == 0)    return INCREMENT;
	if(strcmp(yytext,"--") == 0)    return DECREMENT;
	if(strcmp(yytext,"&") == 0)     return BITWISE_AND;
	if(strcmp(yytext,"*") == 0)     return MUL;
	if(strcmp(yytext,"+") == 0)     return ADD;
	if(strcmp(yytext,"-") == 0)     return SUB;
	if(strcmp(yytext,"~") == 0)     return COMPLEMENT;
	if(strcmp(yytext,"!") == 0)     return NOT;
	if(strcmp(yytext,"/") == 0)     return DIV;
	if(strcmp(yytext,"%") == 0)     return MOD;
	if(strcmp(yytext,"<<") == 0)    return SHIFT_LEFT;
	if(strcmp(yytext,">>") == 0)    return SHIFT_RIGHT;
	if(strcmp(yytext,"<") == 0)     return LESS_THAN;
	if(strcmp(yytext,">") == 0)     return GREATER_THAN;
	if(strcmp(yytext,"<=") == 0)    return LESS_EQUAL;
	if(strcmp(yytext,">=") == 0)    return GREATER_EQUAL;
	if(strcmp(yytext,"==") == 0)    return EQ;
	if(strcmp(yytext,"!=") == 0)    return NEQ;
	if(strcmp(yytext,"^") == 0)     return BITWISE_XOR;
	if(strcmp(yytext,"|") == 0)     return BITWISE_OR;
	if(strcmp(yytext,"&&") == 0)    return AND;
	if(strcmp(yytext,"||") == 0)    return OR;
	if(strcmp(yytext,"?") == 0)     return QUES_MARK;
	if(strcmp(yytext,":") == 0)     return COLON;
	if(strcmp(yytext,";") == 0)     return SEMICOLON;
	if(strcmp(yytext,"...") == 0)   return DOTS;
	if(strcmp(yytext,"=") == 0)     return ASSIGN;
	if(strcmp(yytext,"*=") == 0)    return STAR_EQ;
	if(strcmp(yytext,"/=") == 0)    return DIV_EQ;
	if(strcmp(yytext,"%=") == 0)    return MOD_EQ;
	if(strcmp(yytext,"+=") == 0)    return ADD_EQ;
	if(strcmp(yytext,"-=") == 0)    return SUB_EQ;
	if(strcmp(yytext,"<<=") == 0)   return SHIFT_LEFT_EQ;
	if(strcmp(yytext,">>=") == 0)   return SHIFT_RIGHT_EQ;
	if(strcmp(yytext,"&=") == 0)    return BITWISE_AND_EQ;
	if(strcmp(yytext,"^=") == 0)    return XOR_EQ;
	if(strcmp(yytext,"|=") == 0)    return BITWISE_OR_EQ;
	if(strcmp(yytext,",") == 0)     return COMMA;
	if(strcmp(yytext,"#") == 0)     return HASH;

}
"/*"                            { BEGIN(multi_line_comment); }
<multi_line_comment>"*/"        { BEGIN(INITIAL); }
<multi_line_comment>.           { }
<multi_line_comment>"\n"        { yylineno++; }

"//"                            { BEGIN(single_line_comment); }
<single_line_comment>"\n"       { BEGIN(INITIAL); }
<single_line_comment>.          { }

"\n"                            { yylineno++; }

"\n"|" "|"\t"	{}

.               {}

%%
int yywrap(void) {
    return 1;
}
