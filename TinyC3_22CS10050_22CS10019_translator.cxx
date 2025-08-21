#include "TinyC3_22CS10050_22CS10019_translator.h"

// Global variables
QuadArray qArr;
SymbolTable* currentST;             
SymbolTable* globalST;              
int block_count;                 
Symbol* current_symbol;          
TYPE current_type;               


// SymbolType class methods

SymbolType::SymbolType(TYPE t, SymbolType *arr, int w): type(t), width(w), array_type(arr) {}

// Function to get size
int SymbolType::getSize() {

    if(this->type == VOID)
        return 0;

    else if (this->type == CHAR)
        return 1;

    else if (this->type == INT)
        return 4;

    else if (this->type == FLOAT)
        return 8;

    else if (this->type == POINTER)
        return 4;

    else if (this->type == ARRAY)
        return this->width * (this->array_type->getSize());

    else
        return -1;
}

// Function to convert the enum to string
string SymbolType::toString() {

    if(this->type == VOID)
        return "void";

    else if(this->type == CHAR)
        return "char";

    else if(this->type == INT)
        return "int";

    else if(this->type == FLOAT)
        return "float";

    else if(this->type == POINTER)
        return "ptr(" + this->array_type->toString() + ")";

    else if(this->type == FUNCTION)
        return "function";

    else if(this->type == ARRAY)
        return "array(" + to_string(this->width) + ", " + this->array_type->toString() + ")";

    else if(this->type ==  BLOCK)
        return "block";

    else
        return "null";
}


// SymbolTable class methods

SymbolTable::SymbolTable(string name_, SymbolTable *parent_) : name(name_), parent(parent_), count(0) {}

// Function to lookup for a Symmbol
Symbol* SymbolTable::lookup(string name) {
    list<Symbol>::iterator it = (this->symbols).begin();

    while(it != (this->symbols).end()) {
        if(it->name == name)
            return &(*it);
        it++;
    }

    // If the symbol doesnt exist then create a symbol and add it
    Symbol* sym = new Symbol(name);
    (this->symbols).push_back(*sym);

    return &(this->symbols).back();
}


void SymbolTable::update() {
    vector<SymbolTable *> nested_tables; 
    int offset;

    list<Symbol>::iterator it = (this->symbols).begin();

    while(it != (this->symbols).end()) {
        if (it == (this->symbols).begin()) {
            it->offset = 0;
            offset = it->size;
        }
        else {
            it->offset = offset;
            offset += it->size;
        }
        if (it->nestedTable) {
            nested_tables.push_back(it->nestedTable);
        }
        it++;
    }

    vector<SymbolTable*>::iterator it2 = nested_tables.begin();
    while(it2 != nested_tables.end()) {
        (*it2)->update();
        it2++;
    }
}

// Function to print the symbol table
void SymbolTable::print() {

    cout<<"---------------------------------------------------------------------------------------------"<<endl;
    cout<<"Symbol Table : "<<this->name<<"\t\t\t\t\t\tParent: "<<(this->parent == NULL ? "NULL" : this->parent->name)<<endl;
    cout<<"---------------------------------------------------------------------------------------------"<<endl;
    cout<<"Name\t\t\tType\t\tInitial Value\tSize\tOffset\t\tNested Table"<<endl;

    vector<SymbolTable *> nested_tables;

    list<Symbol>::iterator it = (this->symbols).begin();
    while(it != (this->symbols).end()){
        cout<<it->name<< "\t\t\t\t" <<it->type->toString()<< "\t\t" <<it->init_val<<"\t"
        <<it->size<<"\t"
        <<it->offset<<"\t"
        <<(it->nestedTable == NULL ? "NULL" : it->nestedTable->name)<<endl;

        if(it->nestedTable != NULL)
            nested_tables.push_back(it->nestedTable);

        it++;
    }

    cout<<"---------------------------------------------------------------------------------------------"<<endl;
    cout<<endl;

    vector<SymbolTable*>::iterator it2 = nested_tables.begin();
    while(it2 != nested_tables.end()) {
        (*it2)->print();
        it2++;
    }
}

// Symbol class methods

Symbol::Symbol(string name_, TYPE t, string init_val_) : name(name_), type(new SymbolType(t)), offset(0), nestedTable(NULL), init_val(init_val_) {
    size = this->type->getSize();
}

Symbol* Symbol::update(SymbolType *type) {
    this->type = type;
    size = this->type->getSize();
    return this;
}

Symbol* Symbol::convert(TYPE ret_type) {

    if (this->type->type == INT) {  
        if (ret_type == FLOAT) {
            // Int to float conversion
            Symbol* temp = gentemp(ret_type);
			qArr.emit(new Quad(temp->name,"int2float(" + this->name + ")",Quad::Q_ASSIGN));
            return temp;
        }

        else if (ret_type == CHAR) {
            // Int to char conversion
            Symbol* temp = gentemp(ret_type);
            qArr.emit(new Quad(temp->name,"int2char(" + this->name + ")",Quad::Q_ASSIGN));
            return temp;
        }
        // No conversion possible so return the original symbol
        return this;
    }
    else if (this->type->type == FLOAT) {
        if (ret_type == INT) {
            // Float to int conversion
            Symbol* temp = gentemp(ret_type);
            qArr.emit(new Quad(temp->name,"float2int(" + this->name + ")",Quad::Q_ASSIGN));
            return temp;
        }

        else if (ret_type == CHAR) {
            // Float to char conversion
            Symbol* temp = gentemp(ret_type);
            qArr.emit(new Quad(temp->name,"float2char(" + this->name + ")",Quad::Q_ASSIGN));
            return temp;
        }
        // No conversion possible so return the original symbol
        return this;
    }
    else if (this->type->type == CHAR)
    {
        if (ret_type == INT) {
            // Char to int conversion
            Symbol* temp = gentemp(ret_type);
            qArr.emit(new Quad(temp->name,"char2int(" + this->name + ")",Quad::Q_ASSIGN));
            return temp;
        }

        else if (ret_type == FLOAT) {
            // char to float conversion
            Symbol* temp = gentemp(ret_type);
            qArr.emit(new Quad(temp->name,"char2float(" + this->name + ")",Quad::Q_ASSIGN));
            return temp;
        }
        // No conversion possible so return the original symbol
        return this;
    }
    // No conversion possible so return the original symbol
    return this;

}

// Quad class methods 

Quad::Quad(string res_, string arg1_, OpCode op_, string arg2_) : op(op_), arg1(arg1_), arg2(arg2_), res(res_) {}

// Function to print a quad 
void Quad::print(){
        static const char* opStrings[] = {
        "+", "-", "*", "/", "%",
        "|", "^", "&", "<<",">>",
        "==", "!=", "<=",">=" ,"<",">",
        "=","=&","=*","=-","!","~",
        "*=","=[]","[]=",
        "goto", "return", "param",
        "call",
        "label",""
    };

    // cout << opStrings[op] << " ";

    // res = arg1 op arg2
    if (op == Q_PLUS || op == Q_MINUS || op == Q_MULT || op == Q_DIV || op == Q_MOD || op == Q_BW_OR || op == Q_BW_XOR || op == Q_BW_AND || op == Q_SHIFT_LEFT || op == Q_SHIFT_RIGHT)
        cout<< this->res<<" = "<<this->arg1<<" "<<opStrings[op]<<" "<<this->arg2<<endl;
    
    // if arg1 op arg2 goto res
    else if (op == Q_EQ || op == Q_NEQ || op == Q_LTE || op == Q_GTE || op == Q_LT || op == Q_GT)
        cout<<"if "<<this->arg1<<" "<<opStrings[op]<< " " << this->arg2<<" goto "<< this->res<<endl;

    // unary operators 
    else if (op == Q_ASSIGN)
        cout<<this->res<<" = "<<this->arg1<<endl;

    else if (op == Q_EQ_AND)
        cout<<this->res<<" = &"<<this->arg1<<endl;
    
    else if (op == Q_EQ_PTR)
        cout<<this->res<<" = *"<<this->arg1<<endl;

    else if (op == Q_EQ_MINUS)
        cout<<this->res<<" = -"<<this->arg1<<endl;

    else if (op == Q_NOT)
        cout<<this->res<<" = !"<<this->arg1<<endl;

    else if (op == Q_COMPLEMENT)
        cout<<this->res<<" = ~"<<this->arg1<<endl;
    
    else if (op == Q_STAR_EQ)
        cout<<"*"<<this->res<<" = "<<this->arg1<<endl;

    else if (op == Q_ARRAY_ACCESS)
        cout<<this->res<<" = "<<this->arg1<<"["<<this->arg2<<"]"<<endl;

    else if (op == Q_ARRAY_STORE)
        cout<<this->res<<"["<<this->arg1<<"]"<<" = "<<this->arg2<<endl;

    else if (op == Q_GOTO)
        cout<<"goto "<<this->res<<endl;

    else if (op == Q_RETURN)
        cout<<"return "<<this->res<<endl;

    else if (op == Q_PARAM)
        cout<<"param "<<this->res<<endl;

    else if (op == Q_CALL)
        cout<<this->res<<" = call "<<this->arg1<<", "<<this->arg2<<endl;

    else if (op == Q_LABEL)
        cout<<this->res<< ":" <<endl;
}

void QuadArray::emit(Quad* q) {
    array.push_back(q);
}

// Expression class methods

void Expression::convert_from_boolean() {
    if (this->type == Expression::BOOLEAN) {
        this->symbol = gentemp(INT);
        // Updating true list
        backpatch(this->truelist, nextinstr());
        qArr.emit(new Quad(this->symbol->name, "true",Quad::Q_ASSIGN));
        qArr.emit(new Quad(to_string(nextinstr() + 1),"",Quad::Q_GOTO,""));
        //Updating flase list
        backpatch(this->falselist, nextinstr());
        qArr.emit(new Quad(this->symbol->name, "false",Quad::Q_ASSIGN));
    }
}

void Expression::convert_to_boolean() {
    if (this->type == Expression::NONBOOLEAN) {
        this->falselist = makelist(nextinstr()); //Updating flase list
        qArr.emit(new Quad("", this->symbol->name,Quad::Q_EQ,"0"));

        this->truelist = makelist(nextinstr());  //Updating true list
        qArr.emit(new Quad("","",Quad::Q_GOTO,""));
    }
}

// Functions for handling binary operations
Expression* process_binary_operation(Expression* left , Array* right, Quad::OpCode op){
    SymbolType *bType = left->symbol->type;
    while(bType->array_type != NULL)
        bType = bType->array_type;

    Symbol *temp;

    if(right->type == Array::ARRAY) {
        temp = gentemp(bType->type);
        qArr.emit(new Quad(temp->name,right->symbol->name,Quad::Q_ARRAY_ACCESS,right->loc->name));
    } 
    else if(right->type == Array::POINTER)
        temp =right->loc;
    else
        temp =right->symbol;

    // If type compatibility is true then we execute the required operation
    Expression* res = new Expression();
    if(typecheck(left->symbol, temp)) {
        res->symbol = gentemp(left->symbol->type->type);
        qArr.emit(new Quad(res->symbol->name,left->symbol->name,op,temp->name));
    } 
    else {
        return NULL;
    }
    return res;
}

Expression* process_binary_operation(Expression* left , Expression* right, Quad::OpCode op){
    Expression* res = new Expression();
    res->symbol = gentemp(left->symbol->type->type);
    qArr.emit(new Quad(res->symbol->name,left->symbol->name,op,right->symbol->name));
    return res;
}

// Function for handling binary comparisions
Expression* process_binary_comp(Expression* left, Expression* right,Quad::OpCode op){
    Expression* res = new Expression();
    res = new Expression();
    res->type = Expression::BOOLEAN;
    res->truelist = makelist(nextinstr());
    res->falselist = makelist(nextinstr() + 1);
    qArr.emit(new Quad("",left->symbol->name,op,right->symbol->name));
    qArr.emit(new Quad("","",Quad::Q_GOTO,""));
    return res;
}

// Function for handling equality expressions
Expression* process_equality_expr(Expression* left, Expression* right,Quad::OpCode op){
    left->convert_from_boolean();
    right->convert_from_boolean();
    Expression* res = new Expression();
    res = new Expression();
    res->type = Expression::BOOLEAN;
    res->truelist = makelist(nextinstr());
    res->falselist = makelist(nextinstr() + 1);
    qArr.emit(new Quad("",left->symbol->name,op,right->symbol->name));
    qArr.emit(new Quad("","",Quad::Q_GOTO,""));
    return res;
}

// Function for handling array indexing
Array* handle_array_indexing(Array* postfix_expr, Expression* expr) {
    Array* result = new Array();
    result->symbol = postfix_expr->symbol;
    result->subarr_type = postfix_expr->subarr_type->array_type;
    result->loc = gentemp(INT); 
    result->type = Array::ARRAY;

    
    if(postfix_expr->type == Array::ARRAY) {// offset calculations for multidimensional arrays
        Symbol* tempSym = gentemp(INT);
        int size = result->subarr_type->getSize();
        qArr.emit(new Quad(tempSym->name, expr->symbol->name, Quad::Q_MULT, to_string(size)));
        qArr.emit(new Quad(result->loc->name, postfix_expr->loc->name, Quad::Q_PLUS, tempSym->name));
    } else { 
        // Offset calculations for 1D array 
        int size = result->subarr_type->getSize();
        qArr.emit(new Quad(result->loc->name, expr->symbol->name, Quad::Q_MULT, to_string(size)));
    }
    return result;
}

// Function for handling postfix expresion increment/decrement
Array* handle_postfix_incdec(Array* expr,string s) {
    Array* result = new Array();
    result->symbol = gentemp(expr->symbol->type->type);
    qArr.emit(new Quad(result->symbol->name, expr->symbol->name, Quad::Q_ASSIGN, ""));
    qArr.emit(new Quad(expr->symbol->name, expr->symbol->name, (s=="+")? Quad::Q_PLUS :Quad::Q_MINUS , "1"));
    return result;
}

// Global Functions

list<int> makelist(int i) {
    return list<int>(1, i);
}

list<int> merge(list<int> l1, list<int> l2) {
    list<int> res = l1;
    res.merge(l2);
    return res;
}

void backpatch(list<int> p, int i) {
    list<int>::iterator it = p.begin();
    while (it != p.end())
    {
        qArr.array[*it - 1]->res = to_string(i);
        it++;
    }
}

// Fumctions to check the compatibility of the Symbols and symbol types  
bool typecheck(Symbol *&a, Symbol *&b)
{
    
    // if types are same, then no need for converison
    if(typecheck(a->type, b->type))
        return true;


    else if(a->type->type == INT || b->type->type == INT) {
        // convert both to int
        a = a->convert(INT);
        b = b->convert(INT);
        return true;
    }

    else if(a->type->type == FLOAT || b->type->type == FLOAT) {
        // convert both to float
        a = a->convert(FLOAT);
        b = b->convert(FLOAT);
        return true;
    }

    // no conversion possible
    else return false;
}

bool typecheck(SymbolType *st1, SymbolType *st2) {
    // recursively checks base type
    if (!st1 && !st2)
        return true;
    else if (!st1 || !st2 || st1->type != st2->type)
        return false;
    else
        // recursive call
        return typecheck(st1->array_type, st2->array_type);
}

// Returns the next possible instruction
int nextinstr() { return qArr.array.size() + 1; }

// Generates temporary variable and returns it
Symbol *gentemp(TYPE type, string val) {
    Symbol *temp = new Symbol("t" + to_string(currentST->count++), type, val);
    (currentST->symbols).push_back(*temp);
    return temp;
}

// Chnages Table
void changeTable(SymbolTable *ST) { 
    currentST = ST; 
}

// Function to print the all the qauds in the quad array
void QuadArray::print() {
    cout<<"Three Address Codes:"<<endl;
    for(int i = 0; i < qArr.array.size(); i++) {
        cout<<i+1<<": ";
        qArr.array[i]->print();
    }
}

int main() {

    block_count = 0;                        // Initial Block count is 0

    globalST = new SymbolTable("global");  
    currentST = globalST;

    yyparse();

    globalST->update();                     // Updates the offsets for all the aymbols in the Table
    globalST->print();                      // Printing Global Symbol Table
    
    qArr.print();                           // Printing all 

    return 0;
}