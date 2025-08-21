#ifndef _TRANSLATOR_H
#define _TRANSLATOR_H

#include <iostream>
#include <string>
#include <vector>
#include <list>
#include <string.h>

extern int yyparse(); 

using namespace std;

class SymbolType;      
class SymbolTable;     
class Symbol;       
class Quad;         
class Expression;   
class Array;       
class Statement;  


enum TYPE {VOID,CHAR, INT, FLOAT, POINTER, FUNCTION, ARRAY, BLOCK};

// Defines the type of a symbol
class SymbolType {
    public:
        TYPE type;              // Type of the symbol
        int width;              // Width of the symbol for array storage calculations
        SymbolType *array_type;      // Nested type for arrays

        SymbolType(TYPE t, SymbolType *arr = NULL, int w = 1);  // constructor

        int getSize();          // Computes the size of symbol type

        string toString();      // Returns the string representation of the type
};

// Class for Symbol table
class SymbolTable {
    public:
        string name;                // Name of the symbol table
        list <Symbol> symbols;      // List of symbols in the Symbol table
        SymbolTable *parent;        // Pointer to parent Symbol table
        int count;                  // Number of entries in the table
        int temp_count;             // Number of temperoray variables

        SymbolTable(string = "NULL", SymbolTable * = NULL); // Constructor

        Symbol* lookup(string);  // Lookup for a Symmbol

        void print();  // Function to print the Symbol table

        void update(); // Update the symbol table
};

// Represents an entry in symbol table
class Symbol {
    public:
        string name;            // Name of symbol
        int size;               // Size of the symbol
        int offset;             // Offset in symbol table
        SymbolType *type;         // Type of symbol
        SymbolTable *nestedTable;    // For functions
        string init_val;        // Initial value if any

        Symbol(string, TYPE = INT, string = "-");  // Constructor

        Symbol* update(SymbolType*);  

        Symbol* convert(TYPE);  
};

// Represents an intermedte code
class Quad {
    public:

        enum OpCode {   // enum for the operations in quad
            Q_PLUS, Q_MINUS, Q_MULT, Q_DIV, Q_MOD, 
            Q_BW_OR,Q_BW_XOR,Q_BW_AND, Q_SHIFT_LEFT,Q_SHIFT_RIGHT,
            Q_EQ,Q_NEQ,Q_LTE,Q_GTE,Q_LT,Q_GT,
            Q_ASSIGN,Q_EQ_AND,Q_EQ_PTR,Q_EQ_MINUS,Q_NOT,Q_COMPLEMENT,
            Q_STAR_EQ,Q_ARRAY_ACCESS,Q_ARRAY_STORE,
            Q_GOTO, Q_RETURN, Q_PARAM,Q_CALL,Q_LABEL ,Q_NOTHING       
        };

        OpCode op;              // Operation code for the type of operation
        string arg1;            // First operand for the operation
        string arg2;            // Second operand for the operation
        string res;             // Result of the operation

        Quad(string, string ="", OpCode = Q_NOTHING, string = "");  // Constructor
        void print();                                               // Function to print a quad
};

// Stores list of quads generated for intermediate code
class QuadArray {
    public:
        vector<Quad*> array;  // Vector of quads

        void print();         // Function to print quad array
        void emit(Quad* q);
};

// class for dealing expressions
class Expression {
    public:
        Symbol *symbol;                             // Symbol for the expression
        enum typeEnum {NONBOOLEAN, BOOLEAN} type;   // Type of the expression 
        list<int> truelist;                         // Truelist for the expression
        list<int> falselist;                        // Falselist for the expression
        list<int> nextlist;                         // Nextlist for the expression
        string arrayOffset;                         // Offset for array expressions
        
        void convert_to_boolean();  // Helper functions to convert boolean expression to integer
        void convert_from_boolean();  // Helper functions to convert integer expression to boolean
};

// class for dealing arrays
class Array {
    public:
        Symbol *loc;                                    // Location of the array
        enum typeEnum {NONE, POINTER, ARRAY} type;      // Type of the array
        Symbol *symbol;                                 // Symbol corresponding to the array
        SymbolType *subarr_type;                        // For multidimensional arrays
};


class Statement {
    public:
        list<int> nextlist;     // nextlist for the statement

};

// Global variables

extern QuadArray qArr;    
// Stores the list of intermediate code instructions (quads)

extern SymbolTable* currentST;      
// Points to the current symbol table 

extern SymbolTable* globalST;     
// Points to the global symbol table 

extern int block_count;       
// Tracks the number of code blocks

extern Symbol* current_symbol;  
//Points to the currently processed symbol

extern TYPE current_type;               
// Stores the currently processing data type


// Global functions mentioned in the assignment

list<int> makelist(int);  
// Takes an initail value as input and returns a new list containing the initial value

list<int> merge(list<int>, list<int>); 
// Takes two lists as input and returns the concatenated list

void backpatch(list<int>, int); 
// Takes a list and an integer(address value) and inserts the integer as the target label 
// for each of the instructions on the list

bool typecheck(Symbol *&, Symbol *&);  
bool typecheck(SymbolType*, SymbolType*);
// Checks the compatibility of the Symbols and symbol types for convertion


// Other functions
int nextinstr();
Symbol *gentemp(TYPE, string = "-");
void changeTable(SymbolTable *);
Expression* process_binary_operation(Expression* left , Array* right, Quad::OpCode op);
Expression* process_binary_operation(Expression* left , Expression* right, Quad::OpCode op);
Expression* process_binary_comp(Expression* left, Expression* right,Quad::OpCode op);
Expression* process_equality_expr(Expression* left, Expression* right,Quad::OpCode op);
Array* handle_array_indexing(Array* postfixExpr, Expression* expr);
Array* handle_postfix_incdec(Array* postfixExpr,string s);

#endif