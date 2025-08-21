%{
    #include "TinyC3_22CS10050_22CS10019_translator.h"
    extern int yylex();
    extern int yylineno;
    extern char *yytext;
    void yyerror(const char*);
%}

%union {
    int int_value;          // Integer values
    char* float_value;      // Floating point values as strings
    char* char_value;       // Character values as strings
    char* sval;             // String values
    char* unary_op;         // Unary operators
    int instr_num;          // Instruction number
    int num_params;         // Parameter count
    Expression* expr;       // Expression type
    Statement* stmt;        // Statement type
    Array* array;           // Array type
    SymbolType* sym_type;   // Type of a symbol
    Symbol* symbol;         // Symbol data
}

%token <symbol> IDENTIFIER
%token <int_value> INTEGER_CONSTANT
%token <float_value> FLOAT_CONSTANT
%token <char_value> CHARACTER_CONSTANT
%token <sval> STRING_LITERAL

%start translation_unit

%right THEN ELSE

%token  AUTO BREAK CASE CHAR_TYPE CONST CONTINUE DEFAULT DO DOUBLE ENUM EXTERN FLOAT_TYPE FOR GOTO IF INLINE INT_TYPE LONG REGISTER RESTRICT RETURN SHORT SIGNED SIZEOF STATIC STRUCT SWITCH TYPEDEF UNION UNSIGNED VOID_TYPE VOLATILE WHILE _BOOL _COMPLEX _IMAGINARY 


%token  SQUARE_OPEN_BRACKET SQUARE_CLOSE_BRACKET
%token  ROUND_OPEN_BRACKET ROUND_CLOSE_BRACKET
%token  CURLY_OPEN_BRACKET CURLY_CLOSE_BRACKET

%token  DOT IMPLIES INCREMENT DECREMENT BITWISE_AND MUL ADD SUB COMPLEMENT NOT DIV MOD SHIFT_LEFT SHIFT_RIGHT LESS_THAN GREATER_THAN 
%token  LESS_EQUAL GREATER_EQUAL EQ NEQ BITWISE_XOR BITWISE_OR AND OR
%token  QUES_MARK COLON SEMICOLON DOTS ASSIGN 
%token  STAR_EQ DIV_EQ MOD_EQ ADD_EQ SUB_EQ SHIFT_LEFT_EQ SHIFT_RIGHT_EQ BITWISE_AND_EQ XOR_EQ BITWISE_OR_EQ 
%token  COMMA HASH 


%type<unary_op> unary_operator

// number of parameters, in case of function call
%type<num_params> argument_expression_list argument_expression_listopt

// expressions
%type<expr> 
    exclusive_OR_expression
     expression expression_opt 
     expression_statement 
     inclusive_OR_expression
     logical_AND_expression
     primary_expression multiplicative_expression additive_expression shift_expression relational_expression equality_expression   conditional_expression assignment_expression AND_expression logical_OR_expression

// arrays
%type<array> postfix_expression unary_expression cast_expression

// statements
%type<stmt> selection_statement block_item_list_opt
%type <stmt>  statement compound_statement iteration_statement labeled_statement  jump_statement block_item block_item_list 

// symbol type
%type<sym_type> pointer

// symbol
%type<symbol> initializer direct_declarator init_declarator declarator

// non-terminals used for backpatching
%type <instr_num> M; 
%type <stmt> N; 
%%

// ----------1. Declarations----------


primary_expression:IDENTIFIER
        { 
            $$ = new Expression(); // Creating a new expression for storing the symbol
            $$->symbol = $1; // Link expression to the symbol
            $$->type = Expression::NONBOOLEAN; 
        }

    | INTEGER_CONSTANT 
        { 
            $$ = new Expression(); // New expression for integer constant
            $$->symbol = gentemp(INT, to_string($1)); // Generate temporary symbol for integer
            qArr.emit(new Quad($$->symbol->name,to_string($1),Quad::Q_ASSIGN,""));
        }

    | FLOAT_CONSTANT 
        { 
            $$ = new Expression(); // New expression for float constant
            $$->symbol = gentemp(FLOAT, $1); // Generate temporary symbol for float
            qArr.emit(new Quad($$->symbol->name,$1,Quad::Q_ASSIGN,""));
        }

    | CHARACTER_CONSTANT 
        { 
            $$ = new Expression(); // New expression for character constant
            $$->symbol = gentemp(CHAR, $1); // Generate temporary symbol for char
            qArr.emit(new Quad($$->symbol->name,$1,Quad::Q_ASSIGN,""));
        }

    | STRING_LITERAL 
        { 
            $$ = new Expression(); // New expression for string literal
            $$->symbol = gentemp(POINTER, $1); // Generate temporary symbol for string
            $$->symbol->type->array_type = new SymbolType(CHAR); 
        }

    | ROUND_OPEN_BRACKET expression ROUND_CLOSE_BRACKET
        { 
            $$ = $2; // Pass through expression in parentheses
        }
    ;


postfix_expression: primary_expression
    {
        $$ = new Array(); // Initialize new array for primary expression
        $$->symbol = $1->symbol;
        $$->loc = $$->symbol;
        $$->subarr_type = $1->symbol->type;
    }
    | postfix_expression SQUARE_OPEN_BRACKET expression SQUARE_CLOSE_BRACKET
    { 
        $$ = handle_array_indexing($1, $3); // Handle array indexing with expression
    }
    | postfix_expression ROUND_OPEN_BRACKET argument_expression_listopt ROUND_CLOSE_BRACKET
    {
        $$ = new Array(); // Function call
        $$->symbol = gentemp($1->symbol->type->type);
		qArr.emit(new Quad( $$->symbol->name,$1->symbol->name,Quad::Q_CALL,to_string($3)));
    }
    | postfix_expression DOT IDENTIFIER{ /* Structure member access with dot operator*/ }
    | postfix_expression IMPLIES IDENTIFIER { /*Structure member access with arrow operator*/ }
    | postfix_expression INCREMENT
    {
        $$ = handle_postfix_incdec($1,"+"); // Handle postfix increment
    }
    | postfix_expression DECREMENT
    {
        $$ = handle_postfix_incdec($1,"-"); // Handle postfix decrement
    }
    | ROUND_OPEN_BRACKET type_name ROUND_OPEN_BRACKET CURLY_OPEN_BRACKET initializer_list CURLY_CLOSE_BRACKET { /*Initialization using curly braces*/}
    | ROUND_OPEN_BRACKET type_name ROUND_OPEN_BRACKET  CURLY_OPEN_BRACKET initializer_list COMMA CURLY_CLOSE_BRACKET { /*Initialization with trailing comma*/ }
    ;

argument_expression_listopt
    : argument_expression_list 
    { 
        $$ = $1; // Pass the list of arguments
    }
	|   
    { 
        $$ = 0; // No arguments provided
    }
  	;

argument_expression_list
    : assignment_expression
    {
        $$ = 1; // Single argument
		qArr.emit(new Quad( $1->symbol->name,"",Quad::Q_PARAM,"")); // Emit parameter quad
    }

    | argument_expression_list COMMA assignment_expression
    {
        $$ = $1 + 1; // Increment argument count
		qArr.emit(new Quad( $3->symbol->name,"",Quad::Q_PARAM,"")); // Emit parameter quad for next argument
    }
    ;

unary_expression
    : postfix_expression
    {
        $$ = $1; // Pass through postfix expression
    }
    | INCREMENT unary_expression
    {
        $$ = $2;
		qArr.emit(new Quad( $2->symbol->name, $2->symbol->name,Quad::Q_PLUS,"1")); // Emit increment operation
    }
    | DECREMENT unary_expression
    { 
        $$ = $2;
		qArr.emit(new Quad( $2->symbol->name, $2->symbol->name,Quad::Q_MINUS,"1")); // Emit decrement operation
    }
    | unary_operator cast_expression
    {
        $$ = new Array();

        if(strcmp($1, "&") == 0) {
            $$->symbol = gentemp(POINTER); // Address of "->" generate new pointer type
            $$->symbol->type->array_type = $2->symbol->type;
			qArr.emit(new Quad( $$->symbol->name, $2->symbol->name,Quad::Q_EQ_AND,""));
        } 
        
        else if(strcmp($1, "*") == 0) {
            $$->symbol = $2->symbol; // Dereference operator
            $$->loc = gentemp($2->loc->type->array_type->type);
            $$->loc->type->array_type = $2->loc->type->array_type->array_type;
            $$->type = Array::POINTER;
			qArr.emit(new Quad( $$->loc->name, $2->loc->name,Quad::Q_EQ_PTR,""));
        } 

        else if(strcmp($1, "+") == 0) {
            $$ = $2; // Unary plus
        } 
        else { 
            $$ = new Array();
            $$->symbol = gentemp($2->symbol->type->type);
            
            if (strcmp($1,"-")==0){
				qArr.emit(new Quad( $$->symbol->name, $2->symbol->name,Quad::Q_EQ_MINUS,"")); // Unary minus
			}
            else if(strcmp($1,"~")==0){
				qArr.emit(new Quad( $$->symbol->name, $2->symbol->name,Quad::Q_COMPLEMENT,"")); // Bitwise NOT
			}
			else{
				qArr.emit(new Quad( $$->symbol->name, $2->symbol->name,Quad::Q_NOT,"")); // Logical NOT
			}
        }
    }
    | SIZEOF unary_expression {  }
    | SIZEOF ROUND_OPEN_BRACKET type_name ROUND_OPEN_BRACKET { }
    ;

unary_operator
    : BITWISE_AND { $$ = strdup("&");}  // Bitwise AND operator
	| MUL { $$ = strdup("*");}          // Dereference operator
	| ADD { $$ = strdup("+");}          // Unary plus
	| SUB { $$ = strdup("-");}          // Unary minus
	| COMPLEMENT { $$ =strdup("~");}    // Bitwise NOT
	| NOT { $$ = strdup("!");}          // Logical NOT
	;

cast_expression
    : unary_expression {
        $$ = $1;    // Pass through unary expression
    }
    | ROUND_OPEN_BRACKET type_name ROUND_OPEN_BRACKET cast_expression
    {
        $$=new Array();				
        $$->symbol = $4->symbol->convert(current_type);    // Convert and store the new value of cast expression
    }
    ;

multiplicative_expression 
    : cast_expression
    {  
        $$ = new Expression();

        SymbolType *bType = $1->symbol->type; // Obtain base type of the expression for arrays
        while(bType->array_type != NULL)
            bType = bType->array_type;

        if($1->type == Array::ARRAY) { // Handle array access
            $$->symbol = gentemp(bType->type);
			qArr.emit(new Quad( $$->symbol->name, $1->symbol->name,Quad::Q_ARRAY_ACCESS,$1->loc->name));
        } 
        
        else if($1->type == Array::POINTER) 
            $$->symbol = $1->loc; // Assign the location of the pointer

        else
            $$->symbol = $1->symbol; // Handle normal variable
    }
    | multiplicative_expression MUL cast_expression

    { 
        Expression* temp = process_binary_operation($1,$3,Quad::Q_MULT);
        if(temp!=NULL){
            $$ = temp ; // Assign result of multiplication
        } 
        else{
            yyerror("Type mismatch!"); // Handle type mismatch
        }

    }
    | multiplicative_expression DIV cast_expression
    {     
        Expression* temp = process_binary_operation($1,$3,Quad::Q_DIV);
        if(temp!=NULL){
            $$ = temp ; // Assign result of division
        } 
        else{
            yyerror("Type mismatch!"); // Handle type mismatch
        }
    }
    | multiplicative_expression MOD cast_expression
    {    
        Expression* temp = process_binary_operation($1,$3,Quad::Q_MOD); // Process modulo operation
        if(temp!=NULL){
            $$ = temp ; 
        } 
        else{
            yyerror("Type mismatch!"); // Handle type mismatch
        }  
    }
    ;


additive_expression 
		: multiplicative_expression { $$ = $1;} // Pass through multiplicative expression
		| additive_expression ADD multiplicative_expression
		{   
            if(typecheck($1->symbol, $3->symbol)){
                $$ = process_binary_operation($1,$3,Quad::Q_PLUS) ; 
            } else{
                yyerror("Type mismatch!"); // Handle type mismatch
            }
            
        }
		| additive_expression SUB multiplicative_expression
		{     
            if(typecheck($1->symbol, $3->symbol)){
                $$ = process_binary_operation($1,$3,Quad::Q_MINUS);
            }else{
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		;


shift_expression 
		: additive_expression
		{   $$ = $1;  } // Pass through additive expression
		| shift_expression SHIFT_LEFT additive_expression
		{     
            if($3->symbol->type->type == INT) {
                $$ = new Expression(); // Create a new Expression for result
                $$->symbol = gentemp(INT); // Generate a temporary variable for the result
				qArr.emit(new Quad( $$->symbol->name, $1->symbol->name,Quad::Q_SHIFT_LEFT,$3->symbol->name));
            } 
            else {
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		| shift_expression SHIFT_RIGHT additive_expression
		{     
            if($3->symbol->type->type == INT) {
                $$ = new Expression(); // Create a new Expression for result
                $$->symbol = gentemp(INT); // Generate a temporary variable for the result
				qArr.emit(new Quad( $$->symbol->name, $1->symbol->name,Quad::Q_SHIFT_RIGHT,$3->symbol->name));
            } 
            else {
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		;


relational_expression 
		: shift_expression // Pass through shift expression
		{    $$ = $1; }
		| relational_expression LESS_THAN shift_expression
		{   
            // Process less than comparison  
            if(typecheck($1->symbol, $3->symbol)){
                $$ = process_binary_comp($1,$3,Quad::Q_LT);
            }else{
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		| relational_expression GREATER_THAN shift_expression
		{   
            // Process greater than comparison  
            if(typecheck($1->symbol, $3->symbol)){
                $$ = process_binary_comp($1,$3,Quad::Q_GT);
            }else{
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		| relational_expression LESS_EQUAL shift_expression
		{   
            // Process less than or equal comparison  
            if(typecheck($1->symbol, $3->symbol)){
                $$ = process_binary_comp($1,$3,Quad::Q_LTE);
            }else{
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		| relational_expression GREATER_EQUAL shift_expression
		{   
            // Process greater than or equal comparison  
            if(typecheck($1->symbol, $3->symbol)){
                $$ = process_binary_comp($1,$3,Quad::Q_GTE);
            }else{
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		;


equality_expression 
		: relational_expression
		{     
            $$ = $1; // Pass through relational expression
        }
		| equality_expression EQ relational_expression
		{   
            // Process equality comparison  
            if(typecheck($1->symbol, $3->symbol)) {
                $$ = process_equality_expr($1,$3,Quad::Q_EQ);
            } 
            else {
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		| equality_expression NEQ relational_expression
		{   
            // Process inequality comparison  
            if(typecheck($1->symbol, $3->symbol)) {
                $$ = process_equality_expr($1,$3,Quad::Q_NEQ);
            }
            else {
                yyerror("Type mismatch!"); // Handle type mismatch
            }
        }
		;


AND_expression 
		: equality_expression
		{   $$ = $1;  } // Pass through equality expression
		| AND_expression BITWISE_AND equality_expression
		{     
            $1->convert_from_boolean(); // Convert operands from boolean
            $3->convert_from_boolean(); // Convert operands from boolean

            $$ = new Expression();
            $$->type = Expression::NONBOOLEAN; // Set type to non-boolean
            $$->symbol = gentemp(INT); // Generate a temporary variable for the result
			qArr.emit(new Quad( $$->symbol->name, $1->symbol->name,Quad::Q_BW_AND,$3->symbol->name));
        }
		;


exclusive_OR_expression 
		: AND_expression
		{     
            $$ = $1; // Pass through AND expression
        }
		| exclusive_OR_expression BITWISE_XOR AND_expression
		{     
            $1->convert_from_boolean(); // Convert operands from boolean
            $3->convert_from_boolean(); // Convert operands from boolean

            $$ = new Expression();
            $$->type = Expression::NONBOOLEAN; // Set type to non-boolean
            $$->symbol = gentemp(INT); // Generate a temporary variable for the result
			qArr.emit(new Quad( $$->symbol->name, $1->symbol->name,Quad::Q_BW_XOR,$3->symbol->name));
        }
		;


inclusive_OR_expression 
		: exclusive_OR_expression
		{     
            $$ = $1; // depends on exclusive OR expression
        }
		| inclusive_OR_expression BITWISE_OR exclusive_OR_expression
		{     
            $1->convert_from_boolean(); // Convert operands from boolean
            $3->convert_from_boolean(); // Convert operands from boolean

            $$ = new Expression();
            $$->type = Expression::NONBOOLEAN; // Set type to non-boolean
            $$->symbol = gentemp(INT); // Generate a temporary variable for the result
			qArr.emit(new Quad( $$->symbol->name, $1->symbol->name,Quad::Q_BW_OR,$3->symbol->name));
        }
 		;


logical_AND_expression 
		: inclusive_OR_expression
		{  $$ = $1;   } // Pass through inclusive OR expression
		| logical_AND_expression AND  M inclusive_OR_expression
		{   
            $1->convert_to_boolean();
            $4->convert_to_boolean();

            $$ = new Expression();
            $$->type = Expression::BOOLEAN; // Set type to boolean

            backpatch($1->truelist, $3); // Backpatching
            $$->truelist = $4->truelist; 
            $$->falselist = merge($1->falselist, $4->falselist); 
        }
		;


logical_OR_expression 
		: logical_AND_expression
		{    
            $$ = $1;  // Pass through logical AND expression
        }
		| logical_OR_expression OR M logical_AND_expression
		{     
            $1->convert_to_boolean();
            $4->convert_to_boolean();

            $$ = new Expression();
            $$->type = Expression::BOOLEAN; // Set type to boolean

            backpatch($1->falselist, $3); // Backpatching
            $$->truelist = merge($1->truelist, $4->truelist); 
            $$->falselist = $4->falselist; 

        }
		;


conditional_expression 
		: logical_OR_expression
		{   $$ = $1; } // Directly assign the value from logical_OR_expression
		| logical_OR_expression N QUES_MARK M expression N COLON M conditional_expression
		{   
            // Create a temporary variable for the result of the conditional expression and emit first assignment of true branch
            $$->symbol = gentemp($5->symbol->type->type);
			qArr.emit(new Quad( $$->symbol->name, $9->symbol->name,Quad::Q_ASSIGN,""));

            // Create a list for the next instruction
            list<int> l = makelist(nextinstr());
			qArr.emit(new Quad( "","",Quad::Q_GOTO,"")); // Emit a goto for the false branch

            // Backpatch the instruction for the true case
            backpatch($6->nextlist, nextinstr());
			qArr.emit(new Quad( $$->symbol->name, $5->symbol->name,Quad::Q_ASSIGN,"")); // Emit assignment for the true case

            l = merge(l, makelist(nextinstr())); // Merge the lists and emit the goto for the false branch
			qArr.emit(new Quad( "","",Quad::Q_GOTO,""));

            backpatch($2->nextlist, nextinstr());

            $1-> convert_to_boolean();

            // Backpatch true and false lists for branching
            backpatch($1->truelist, $4);
            backpatch($1->falselist, $8); 

            backpatch(l, nextinstr());
        }
		;


assignment_expression 
		: conditional_expression
		{     
            $$ = $1; // Directly assign from conditional expression
        }
		| unary_expression assignment_operator assignment_expression
		{   
            // Handle assignment operations based on the type of the left-hand side  
            if($1->type == Array::ARRAY) {
                // For array assignment
                $3->symbol = $3->symbol->convert($1->subarr_type->type);
				qArr.emit(new Quad(  $1->symbol->name,$1->loc->name,Quad::Q_ARRAY_STORE,$3->symbol->name));
            } 
            else if ($1->type == Array::POINTER) {
                // For pointer assignment
                $3->symbol = $3->symbol->convert($1->loc->type->type);
				qArr.emit(new Quad( $1->loc->name, $3->symbol->name,Quad::Q_STAR_EQ,""));
            } 
            else {
                // For regular variable assignment
                $3->symbol = $3->symbol->convert($1->symbol->type->type);
				qArr.emit(new Quad( $1->symbol->name, $3->symbol->name,Quad::Q_ASSIGN,""));
            }
            $$ = $3; // Return the result of the assignment
        }
		;


assignment_operator
		: ASSIGN { }            
		| STAR_EQ { }           
		| DIV_EQ { }            
		| MOD_EQ { }            
		| ADD_EQ { }            
		| SUB_EQ { }            
		| SHIFT_LEFT_EQ { }     
		| SHIFT_RIGHT_EQ { }    
		| BITWISE_AND_EQ { }    
		| XOR_EQ { }            
		| BITWISE_OR_EQ { }     

		;

expression 
		: assignment_expression
		{  $$ = $1;   } // Directly assign from assignment expression
		| expression COMMA assignment_expression
		{  }
		;

constant_expression 
		: conditional_expression 
        {  } 
		;

/*  ------------ 2 . Declarations ------------------ */

declaration 
		: declaration_specifiers init_declarator_list_opt SEMICOLON
		{  }
		;

init_declarator_list_opt 
		: init_declarator_list { }
		|   { }
		;


declaration_specifiers 
		: storage_class_specifier declaration_specifiers_opt { }
		| type_specifier declaration_specifiers_opt { }
		| type_qualifier declaration_specifiers_opt { }
		| function_specifier declaration_specifiers_opt { }
		;


declaration_specifiers_opt 
		: declaration_specifiers { }
		|   { }
		;


init_declarator_list 
		: init_declarator
		{     }
		| init_declarator_list COMMA init_declarator
		{     }
		;


init_declarator 
		: declarator
		{  $$ = $1;   } // Assign the declarator to the return value
		| declarator ASSIGN initializer
		{   
            // If the initializer value is not a default, set the initializer value  
            if($3->init_val != "-") $1->init_val = $3->init_val;
			qArr.emit(new Quad($1->name,$3->name,Quad::Q_ASSIGN,""));
        }
		;


storage_class_specifier 
		: EXTERN    { }
		| STATIC    { }
        | AUTO      { }
        | REGISTER  { }
		;


type_specifier 
		: VOID_TYPE
		{  
            current_type = VOID;   
        }
		| CHAR_TYPE
		{  
            current_type = CHAR;   
        }
        | INT_TYPE
		{  
            current_type = INT;   
        }
        | FLOAT_TYPE
		{  
            current_type = FLOAT;   
        }
		| SHORT { }
		| LONG  { }
		| DOUBLE { }
        | SIGNED { }
        | UNSIGNED { }
        ;



specifier_qualifier_list 
		: type_specifier specifier_qualifier_list_opt
		{ }
		| type_qualifier specifier_qualifier_list_opt
		{ }
		;


specifier_qualifier_list_opt 
		: specifier_qualifier_list  { }
		|                      { }
		;


type_qualifier 
		: CONST
		{     }
		| RESTRICT
		{     }
		| VOLATILE
		{     }
		;


function_specifier 
		: INLINE
		{     }
		;


declarator 
		: pointer direct_declarator
		{     
            SymbolType *temp = $1;
            while(temp->array_type != NULL) { // Finding base type for multi dimensional arrays
                temp = temp->array_type; // Traverse to the base type of the array
            }
            // Updating type of declarator
            temp->array_type = $2->type; // Set the array type in the base type
            $$ = $2->update($1); // Update the declarator with the pointer information
        }
        | direct_declarator
        {

        }
		;


direct_declarator 
		: IDENTIFIER
		{     
            $$ = $1->update(new SymbolType(current_type)); // Variable declaration 
            current_symbol = $$; // Update the current symbol to this identifier
        }
		| ROUND_OPEN_BRACKET declarator ROUND_CLOSE_BRACKET
		{     
            $$ = $2; // Return the declarator within parentheses
        }
		| direct_declarator SQUARE_OPEN_BRACKET type_qualifier_list assignment_expression SQUARE_CLOSE_BRACKET  { }
        | direct_declarator SQUARE_OPEN_BRACKET type_qualifier_list SQUARE_CLOSE_BRACKET    { } 
        | direct_declarator SQUARE_OPEN_BRACKET assignment_expression SQUARE_CLOSE_BRACKET
		{     
            SymbolType *temp = $1->type, *prev = NULL;
            while(temp->type == ARRAY) { 
                prev = temp;
                temp = temp->array_type; // Traverse to the base type of the array
            }

            if(prev != NULL) { 
                // In multi dimensional array base is obtained from temp
                prev->array_type =  new SymbolType(ARRAY, temp, atoi($3->symbol->init_val.c_str()));	
                $$ = $1->update($1->type);
            }
            else { // 1-D array
                SymbolType* new_type = new SymbolType(ARRAY, $1->type, atoi($3->symbol->init_val.c_str()));
                $$ = $1->update(new_type);
            }
        }
        | direct_declarator SQUARE_OPEN_BRACKET SQUARE_CLOSE_BRACKET
		{     
            SymbolType *temp = $1->type, *prev = NULL;
            while(temp->type == ARRAY) { 
                prev = temp;
                temp = temp->array_type; // Traverse to the base type of the array
            }

            if(prev != NULL) { 
                // Multi dimensional array 
                prev->array_type =  new SymbolType(ARRAY, temp, 0);	
                $$ = $1->update($1->type); // Update the declarator with new type information
            }
            else {//1D array
                SymbolType* new_type = new SymbolType(ARRAY, $1->type, 0);
                $$ = $1->update(new_type); // Update with the new array type
            }

        }
		| direct_declarator SQUARE_OPEN_BRACKET STATIC type_qualifier_list assignment_expression SQUARE_CLOSE_BRACKET { }
		| direct_declarator SQUARE_OPEN_BRACKET STATIC assignment_expression SQUARE_CLOSE_BRACKET { }
        | direct_declarator SQUARE_OPEN_BRACKET type_qualifier_list STATIC assignment_expression SQUARE_CLOSE_BRACKET { }
        | direct_declarator SQUARE_OPEN_BRACKET type_qualifier_list MUL SQUARE_CLOSE_BRACKET { }
        | direct_declarator SQUARE_OPEN_BRACKET MUL SQUARE_CLOSE_BRACKET { }

        // Extra non-terminal used to trigger changing of symbol table in case of function
        | direct_declarator ROUND_OPEN_BRACKET CT parameter_type_list ROUND_CLOSE_BRACKET 
        {           
            currentST->name = $1->name; // Set the name of the current symbol table

            if($1->type->type != VOID) {
                Symbol* s = currentST->lookup("return"); // Update return symbol for non-void functions
                s->update($1->type);
            }

            // set nested table for function
            $1->nestedTable = currentST;
            currentST->parent = globalST;

            changeTable(globalST); // change to global table
            current_symbol = $$; //Update current symbol
        }
        | direct_declarator ROUND_OPEN_BRACKET identifier_list ROUND_CLOSE_BRACKET { }
        | direct_declarator ROUND_OPEN_BRACKET CT ROUND_CLOSE_BRACKET
        {
            currentST->name = $1->name; // Set the name of the current symbol table

            if($1->type->type != VOID) {
                Symbol* s = currentST->lookup("return");
                s->update($1->type); // Update return symbol for non-void functions
            }

            $1->nestedTable = currentST;
            currentST->parent = globalST;

            changeTable(globalST); // Change to global table
            current_symbol = $$; // Update current symbol
        }
        ;


pointer 
		: MUL type_qualifier_list_opt
		{     
            $$ = new SymbolType(POINTER); // New pointer
        }
		| MUL type_qualifier_list_opt pointer
		{     
            $$ = new SymbolType(POINTER, $3); // Nested pointer
        }
		;



type_qualifier_list 
		: type_qualifier                        { }
		| type_qualifier_list type_qualifier    { }
		;


type_qualifier_list_opt 
		: type_qualifier_list   { }
		|                  { }
		;


parameter_type_list 
		: parameter_list            { }
		| parameter_list COMMA DOTS { }
		;


parameter_list 
		: parameter_declaration                         { }
		| parameter_list COMMA parameter_declaration    { }
		;


parameter_declaration 
		: declaration_specifiers declarator
		{     }
		| declaration_specifiers
		{     }
		;


identifier_list 
		: IDENTIFIER
		{     }
		| identifier_list COMMA IDENTIFIER
		{     }
		;





type_name 
		: specifier_qualifier_list
		    { }
		;


initializer 
		: assignment_expression
		{   $$ = $1 ->symbol;  }
		| CURLY_OPEN_BRACKET initializer_list CURLY_CLOSE_BRACKET
		{     }
		| CURLY_OPEN_BRACKET initializer_list COMMA CURLY_CLOSE_BRACKET
		{     }
		;


initializer_list 
		: designation_opt initializer
		{   }
		| initializer_list COMMA designation_opt initializer
		{   }
		;


designation 
		: designator_list ASSIGN    { }
		;


designation_opt 
		: designation   { }
		|      { }
		;


designator_list 
		: designator{     }
		| designator_list designator{     }
		;


designator 
		: SQUARE_OPEN_BRACKET constant_expression SQUARE_CLOSE_BRACKET { }
		| DOT IDENTIFIER { }
		;

// ------------- 3 . Statements------------

statement 
		: labeled_statement
		{   }
		| compound_statement
		{   
            $$ = $1; // Assign the result of the compound statement to this statement
        }
		| expression_statement
		{   
            $$ = new Statement(); // Create a new statement for the expression
            $$->nextlist = $1->nextlist; // Link the next list from the expression statement
        }
		| selection_statement
		{  
            $$ = $1; // Assign the result of the selection statement to this statement
        }
		| iteration_statement
		{   
            $$ = $1; // Assign the result of the iteration statement to this statement
        }
		| jump_statement
		{   
            $$ = $1; // Assign the result of the jump statement to this statement
        }
		;


labeled_statement 
		: IDENTIFIER COLON statement
		{   }
		| CASE constant_expression COLON statement
		{   }
		| DEFAULT COLON statement
		{   }
		;


compound_statement 
		: CURLY_OPEN_BRACKET CT block_item_list_opt CURLY_CLOSE_BRACKET
		{     
			// Create a compound statement with optional block items
            $$ = $3; // Assign the block item list to this compound statement
        }
		
		;


block_item_list 
		: block_item
		{  
			
			$$ = $1;   // Assign a single block item to the list
		}
		| block_item_list M block_item
		{     
            
            $$ = $3;                        // Assign the last block item to the list
            backpatch($1->nextlist,$2);     // Link the next list from $1 to the $2
        }
		;


block_item 
		: declaration 
		{   $$ = new Statement();  } // Create a new statement for a declaration
		| statement
		{   $$ = $1;    } // Assign the statement to this block item
		;


block_item_list_opt 
		: block_item_list { $$ = $1; } // Assign the block item list to the optional list
		|  
        {
			// Handle the empty case for block item list
            $$ = new Statement(); // Create an empty statement for the optional case
        }
		; 


expression_statement 
		: expression_opt SEMICOLON
		{   $$ = $1;  } // Assign the expression (if any) to the expression statement
		;


expression_opt 
		: expression        { $$ = $1;} // Assign the expression to the optional expression
		|              
        {
            $$ = new Expression(); // Create a new empty expression for the optional case
        }
		;


selection_statement 
		:  IF ROUND_OPEN_BRACKET expression ROUND_CLOSE_BRACKET M statement N ELSE M statement
		{   
            $$ = new Statement(); // Create a new statement for the if-else construct
            $3-> convert_to_boolean(); // Convert the expression to a boolean
            backpatch($3->truelist, $5); // If true, go to the if-statement (M1)
            backpatch($3->falselist, $9); // If false, go to the else-statement (M2)
            $$->nextlist = merge($10->nextlist, merge($6->nextlist, $7->nextlist)); // Merge next lists to go out after if-else
        }
        | IF ROUND_OPEN_BRACKET expression ROUND_CLOSE_BRACKET M statement N %prec THEN
        {
            $$ = new Statement(); // Create a new statement for the if construct
            $3-> convert_to_boolean(); // Convert the expression to a boolean
            backpatch($3->truelist, $5); // If true, go to the if-statement (M1)
            $$->nextlist = merge($3->falselist, merge($6->nextlist, $7->nextlist)); // Merge next lists for false case
        }
		| SWITCH ROUND_OPEN_BRACKET expression ROUND_CLOSE_BRACKET statement
		{   }
		;


iteration_statement 
		: WHILE M ROUND_OPEN_BRACKET expression ROUND_CLOSE_BRACKET M statement
		{    
            $$ = new Statement(); // Create a new statement for the while loop
            $4-> convert_to_boolean(); // Convert the loop condition to boolean
            backpatch($7->nextlist, $2); // If M1 (statement) is done, go back to the start of the loop
            backpatch($4->truelist, $6); // If true, go to the statement (M2)

            $$->nextlist = $4->falselist; // Go out of while when condition is false
			qArr.emit(new Quad(to_string($2),"",Quad::Q_GOTO,"")); // Emit a GOTO to loop back
        }
		| DO M statement M WHILE ROUND_OPEN_BRACKET expression ROUND_CLOSE_BRACKET SEMICOLON
		{    
            $$ = new Statement();

            $7-> convert_to_boolean(); // Convert the loop condition to boolean

            backpatch($7->truelist, $2); // If true, go to M1 (statement)
            backpatch($3->nextlist, $4); // After M2, check the condition again

            $$->nextlist = $7->falselist; // Go out of do-while when condition is false
        }
		| FOR ROUND_OPEN_BRACKET expression_opt SEMICOLON M expression_opt SEMICOLON M expression_opt N ROUND_CLOSE_BRACKET M statement
		{    
            $$ = new Statement(); 
            $6-> convert_to_boolean(); // Convert the loop condition to boolean

            backpatch($6->truelist, $12); // If true, go to M3 (statement)
            backpatch($10->nextlist, $5); // After N1, go back to check condition (M1)
            backpatch($13->nextlist, $8); // Go to M2 after executing the statement
			qArr.emit(new Quad(to_string($8),"",Quad::Q_GOTO,""));

            $$->nextlist = $6->falselist; // Go out of for when expression is false

        }
		| FOR ROUND_OPEN_BRACKET declaration expression_opt SEMICOLON expression_opt ROUND_CLOSE_BRACKET statement
		{    }
		;


jump_statement 
		: GOTO IDENTIFIER SEMICOLON
		{     }
		| CONTINUE SEMICOLON
		{     }
		| BREAK SEMICOLON
		{     }
		| RETURN  SEMICOLON
        {
            $$ = new Statement(); // Create a new return statement
			qArr.emit(new Quad("","",Quad::Q_RETURN,"")); // Emit a return quad with no value
        }
        | RETURN expression SEMICOLON
		{     
			// Handle return statement with expression
            $$ = new Statement(); 
			qArr.emit(new Quad($2->symbol->name,"",Quad::Q_RETURN,"")); // Emit a return quad with the expression value
        }
		;


// -------------------------------- 4. EXTERNAL DEFINITIONS  --------------------


translation_unit 
		: external_declaration
		{     }
		| translation_unit external_declaration
		{     }
		;


external_declaration
		: function_definition
		{     }
		| declaration
		{     }
		;


function_definition
		: declaration_specifiers declarator declaration_list_opt CT  CURLY_OPEN_BRACKET block_item_list_opt CURLY_CLOSE_BRACKET
		{     
            block_count = 0; 			// Reset block count for the new function
            $2->type->type = FUNCTION;  // Set the type of the declarator to FUNCTION
            changeTable(globalST); 		// Return to the global symbol table
        }
		;


declaration_list
		: declaration
		{     }
        | declaration_list declaration
		{     }
		;


declaration_list_opt
		: declaration_list { }
		|   { }
		;


M:  
    {
        $$ = nextinstr();
    }   
;

N: 
    {
        $$ = new Statement();
        $$->nextlist = makelist(nextinstr());
        qArr.emit(new Quad("","",Quad::Q_GOTO,""));
    }
;

// To change symbol table for  functions
CT:
    {
        if(current_symbol->nestedTable == NULL) {
            changeTable(new SymbolTable("")); // Create a new symbol table if it does not exist
        }
        else {
            changeTable(current_symbol->nestedTable); // Switch to the current symbol's nested table
            qArr.emit(new Quad(currentST->name,"",Quad::Q_LABEL,"")); 
        }
    }
;

%%

// Error handling function
void yyerror(const char* s) {
    printf("ERROR [Line %d] : %s, unable to parse : %s\n", yylineno, s, yytext);
}   